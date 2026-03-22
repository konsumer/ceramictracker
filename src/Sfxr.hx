package;

import ceramic.Float32Array;
import ceramic.Sound;

/**
 * Pure-Haxe port of sfxr / jsfxr.
 * https://github.com/chr15m/jsfxr  (Unlicense)
 *
 * Usage:
 *   var p = new SfxrParams();
 *   p.laserShoot();
 *   var sound = Sfxr.generate(p);   // returns ceramic.Sound
 *   sound.play();
 */

// ── Synthesiser ───────────────────────────────────────────────────────────
class Sfxr {

    static inline var OVERSAMPLING = 8;

    /** Generate a ceramic.Sound from a SfxrParams definition. */
    public static function generate(ps:SfxrParams):Sound {
        var samples = synthesise(ps);
        return Sound.fromSamplesBuffer(samples, samples.length, 1, ps.sample_rate, false);
    }

    /** Synthesise and return a Float32Array of normalised [-1,1] samples. */
    public static function synthesise(ps:SfxrParams):Float32Array {

        // ── Derived initial state ──────────────────────────────────
        var fltw:Float       = Math.pow(ps.lpf_freq, 3) * 0.1;
        var fltw_d:Float     = 1.0 + ps.lpf_ramp * 0.0001;
        var fltdmp:Float     = 5.0 / (1.0 + ps.lpf_resonance * ps.lpf_resonance * 20.0) * (0.01 + fltw);
        if (fltdmp > 0.8) fltdmp = 0.8;
        var enableLPF:Bool   = ps.lpf_freq != 1.0;
        var flthp:Float      = ps.hpf_freq * ps.hpf_freq * 0.1;
        var flthp_d:Float    = 1.0 + ps.hpf_ramp * 0.0003;

        var vibratoSpeed:Float     = ps.vib_speed * ps.vib_speed * 0.01;
        var vibratoAmplitude:Float = ps.vib_strength * 0.5;

        var envLen0 = Std.int(ps.env_attack  * ps.env_attack  * 100000);
        var envLen1 = Std.int(ps.env_sustain * ps.env_sustain * 100000);
        var envLen2 = Std.int(ps.env_decay   * ps.env_decay   * 100000);
        var envPunch = ps.env_punch;

        var flangerOffset:Float      = ps.pha_offset * ps.pha_offset * 1020.0;
        if (ps.pha_offset < 0) flangerOffset = -flangerOffset;
        var flangerOffsetSlide:Float = ps.pha_ramp * ps.pha_ramp;
        if (ps.pha_ramp < 0) flangerOffsetSlide = -flangerOffsetSlide;

        var repeatTime:Int = ps.repeat_speed == 0 ? 0 :
            Std.int(Math.pow(1.0 - ps.repeat_speed, 2) * 20000 + 32);

        var gain:Float = Math.exp(ps.sound_vol) - 1.0;
        var summands   = Std.int(44100 / ps.sample_rate);

        // ── Per-repeat state ───────────────────────────────────────
        var period:Float     = 100.0 / (ps.base_freq * ps.base_freq + 0.001);
        var periodMax:Float  = 100.0 / (ps.freq_limit * ps.freq_limit + 0.001);
        var enableFreqCutoff = ps.freq_limit > 0;
        var periodMult:Float = 1.0 - Math.pow(ps.freq_ramp, 3) * 0.01;
        var periodMultSlide  = -Math.pow(ps.freq_dramp, 3) * 0.000001;

        var dutyCycle:Float  = 0.5 - ps.duty * 0.5;
        var dutyCycleSlide   = -ps.duty_ramp * 0.00005;

        var arpMult:Float    = ps.arpeggiator_mod >= 0
            ? 1.0 - ps.arpeggiator_mod * ps.arpeggiator_mod * 0.9
            : 1.0 + ps.arpeggiator_mod * ps.arpeggiator_mod * 10.0;
        var arpTime:Int      = ps.arpeggiator_speed == 1 ? 0 :
            Std.int(Math.pow(1.0 - ps.arpeggiator_speed, 2) * 20000 + 32);

        // ── Run-time state ─────────────────────────────────────────
        var fltp:Float  = 0; var fltdp:Float = 0; var fltphp:Float = 0;
        var noiseBuffer = new Array<Float>();
        for (i in 0...32) noiseBuffer.push(Math.random() * 2.0 - 1.0);

        var envelopeStage   = 0;
        var envelopeElapsed = 0;
        var vibratoPhase:Float = 0;
        var phase = 0;
        var ipp   = 0;
        var flangerBuffer = new Array<Float>();
        for (i in 0...1024) flangerBuffer.push(0.0);

        var elapsedSinceRepeat = 0;
        var sampleSum:Float = 0;
        var numSummed = 0;

        var out = new Array<Float>();

        var t = 0;
        while (true) {
            t++;

            // Repeat
            if (repeatTime != 0 && ++elapsedSinceRepeat >= repeatTime) {
                elapsedSinceRepeat = 0;
                // reset per-repeat state
                period      = 100.0 / (ps.base_freq * ps.base_freq + 0.001);
                periodMult  = 1.0 - Math.pow(ps.freq_ramp, 3) * 0.01;
                periodMultSlide = -Math.pow(ps.freq_dramp, 3) * 0.000001;
                dutyCycle   = 0.5 - ps.duty * 0.5;
                dutyCycleSlide = -ps.duty_ramp * 0.00005;
                arpMult     = ps.arpeggiator_mod >= 0
                    ? 1.0 - ps.arpeggiator_mod * ps.arpeggiator_mod * 0.9
                    : 1.0 + ps.arpeggiator_mod * ps.arpeggiator_mod * 10.0;
                arpTime     = ps.arpeggiator_speed == 1 ? 0 :
                    Std.int(Math.pow(1.0 - ps.arpeggiator_speed, 2) * 20000 + 32);
            }

            // Arpeggio
            if (arpTime != 0 && t >= arpTime) {
                arpTime = 0;
                period *= arpMult;
            }

            // Frequency slide
            periodMult += periodMultSlide;
            period     *= periodMult;
            if (period > periodMax) {
                period = periodMax;
                if (enableFreqCutoff) break;
            }

            // Vibrato
            var rfperiod = period;
            if (vibratoAmplitude > 0) {
                vibratoPhase += vibratoSpeed;
                rfperiod = period * (1.0 + Math.sin(vibratoPhase) * vibratoAmplitude);
            }
            var iperiod = Std.int(rfperiod);
            if (iperiod < OVERSAMPLING) iperiod = OVERSAMPLING;

            // Duty
            dutyCycle += dutyCycleSlide;
            if (dutyCycle < 0)   dutyCycle = 0;
            if (dutyCycle > 0.5) dutyCycle = 0.5;

            // Envelope
            if (++envelopeElapsed > _envLen(envelopeStage, envLen0, envLen1, envLen2)) {
                envelopeElapsed = 0;
                if (++envelopeStage > 2) break;
            }
            var envf:Float = envelopeElapsed / _envLen(envelopeStage, envLen0, envLen1, envLen2);
            var env_vol:Float;
            if      (envelopeStage == 0) env_vol = envf;
            else if (envelopeStage == 1) env_vol = 1.0 + (1.0 - envf) * 2.0 * envPunch;
            else                         env_vol = 1.0 - envf;

            // Flanger
            flangerOffset += flangerOffsetSlide;
            var iphase = Std.int(Math.abs(flangerOffset));
            if (iphase > 1023) iphase = 1023;

            if (flthp_d != 0) {
                flthp *= flthp_d;
                if (flthp < 0.00001) flthp = 0.00001;
                if (flthp > 0.1)     flthp = 0.1;
            }

            // 8× oversampling
            var sample:Float = 0;
            for (si in 0...OVERSAMPLING) {
                var sub_sample:Float = 0;
                phase++;
                if (phase >= iperiod) {
                    phase %= iperiod;
                    if (ps.wave_type == SfxrWave.NOISE)
                        for (i in 0...32) noiseBuffer[i] = Math.random() * 2.0 - 1.0;
                }

                var fp:Float = phase / iperiod;
                switch (ps.wave_type) {
                    case SfxrWave.SQUARE:
                        sub_sample = fp < dutyCycle ? 0.5 : -0.5;
                    case SfxrWave.SAWTOOTH:
                        sub_sample = fp < dutyCycle
                            ? -1.0 + 2.0 * fp / dutyCycle
                            :  1.0 - 2.0 * (fp - dutyCycle) / (1.0 - dutyCycle);
                    case SfxrWave.SINE:
                        sub_sample = Math.sin(fp * 2.0 * Math.PI);
                    case SfxrWave.NOISE:
                        sub_sample = noiseBuffer[Std.int(phase * 32 / iperiod)];
                    default:
                        sub_sample = 0;
                }

                // Low-pass filter
                var pp = fltp;
                fltw *= fltw_d;
                if (fltw < 0)   fltw = 0;
                if (fltw > 0.1) fltw = 0.1;
                if (enableLPF) {
                    fltdp += (sub_sample - fltp) * fltw;
                    fltdp -= fltdp * fltdmp;
                } else {
                    fltp  = sub_sample;
                    fltdp = 0;
                }
                fltp += fltdp;

                // High-pass filter
                fltphp += fltp - pp;
                fltphp -= fltphp * flthp;
                sub_sample = fltphp;

                // Flanger
                flangerBuffer[ipp & 1023] = sub_sample;
                sub_sample += flangerBuffer[(ipp - iphase + 1024) & 1023];
                ipp = (ipp + 1) & 1023;

                sample += sub_sample * env_vol;
            }

            // Accumulate for sample rate conversion
            sampleSum += sample;
            if (++numSummed >= summands) {
                numSummed = 0;
                sample    = sampleSum / summands;
                sampleSum = 0;
            } else {
                continue;
            }

            sample = sample / OVERSAMPLING * gain;

            // Clamp to [-1, 1]
            if (sample >  1.0) sample =  1.0;
            if (sample < -1.0) sample = -1.0;
            out.push(sample);
        }

        return Float32Array.fromArray(out);
    }

    static inline function _envLen(stage:Int, l0:Int, l1:Int, l2:Int):Int {
        return stage == 0 ? l0 : (stage == 1 ? l1 : l2);
    }

}
