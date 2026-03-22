package;

class SfxrParams {

    public var wave_type       = SfxrWave.SQUARE;

    // Envelope
    public var env_attack    = 0.0;
    public var env_sustain   = 0.3;
    public var env_punch     = 0.0;
    public var env_decay     = 0.4;

    // Frequency
    public var base_freq     = 0.0;
    public var freq_limit    = 0.0;
    public var freq_ramp     = 0.0;
    public var freq_dramp    = 0.0;

    // Vibrato
    public var vib_strength  = 0.0;
    public var vib_speed     = 0.0;

    // Arpeggio
    public var arpeggiator_mod       = 0.0;
    public var arpeggiator_speed     = 0.0;

    // Square duty
    public var duty          = 0.0;
    public var duty_ramp     = 0.0;

    // Repeat
    public var repeat_speed  = 0.0;

    // Flanger
    public var pha_offset    = 0.0;
    public var pha_ramp      = 0.0;

    // Low-pass filter
    public var lpf_freq      = 1.0;
    public var lpf_ramp      = 0.0;
    public var lpf_resonance = 0.0;

    // High-pass filter
    public var hpf_freq      = 0.0;
    public var hpf_ramp      = 0.0;

    // Output
    public var sound_vol       = 0.25;
    public var sample_rate     = 44100;

    public function new() {}

    // ── Serialisation ─────────────────────────────────────────────


    /** Set all params from an object */
    public function fromObj(o:Dynamic):SfxrParams {
        if (o.wave_type        != null) wave_type         = Std.int(o.wave_type);
        if (o.env_attack       != null) env_attack        = o.env_attack;
        if (o.env_sustain      != null) env_sustain       = o.env_sustain;
        if (o.env_punch        != null) env_punch         = o.env_punch;
        if (o.env_decay        != null) env_decay         = o.env_decay;
        if (o.base_freq        != null) base_freq         = o.base_freq;
        if (o.freq_limit       != null) freq_limit        = o.freq_limit;
        if (o.freq_ramp        != null) freq_ramp         = o.freq_ramp;
        if (o.freq_dramp       != null) freq_dramp        = o.freq_dramp;
        if (o.vib_strength     != null) vib_strength      = o.vib_strength;
        if (o.vib_speed        != null) vib_speed         = o.vib_speed;
        if (o.arpeggiator_mod  != null) arpeggiator_mod   = o.arpeggiator_mod;
        if (o.arpeggiator_speed!= null) arpeggiator_speed = o.arpeggiator_speed;
        if (o.duty             != null) duty              = o.duty;
        if (o.duty_ramp        != null) duty_ramp         = o.duty_ramp;
        if (o.repeat_speed     != null) repeat_speed      = o.repeat_speed;
        if (o.pha_offset       != null) pha_offset        = o.pha_offset;
        if (o.pha_ramp         != null) pha_ramp          = o.pha_ramp;
        if (o.lpf_freq         != null) lpf_freq          = o.lpf_freq;
        if (o.lpf_ramp         != null) lpf_ramp          = o.lpf_ramp;
        if (o.lpf_resonance    != null) lpf_resonance     = o.lpf_resonance;
        if (o.hpf_freq         != null) hpf_freq          = o.hpf_freq;
        if (o.hpf_ramp         != null) hpf_ramp          = o.hpf_ramp;
        if (o.sound_vol        != null) sound_vol         = o.sound_vol;
        if (o.sample_rate      != null) sample_rate       = Std.int(o.sample_rate);

        return this;
    }

    /** Get all params as an object */
    public function toObj():Dynamic {
        return {
            wave_type:          wave_type,
            env_attack:         env_attack,
            env_sustain:        env_sustain,
            env_punch:          env_punch,
            env_decay:          env_decay,
            base_freq:          base_freq,
            freq_limit:         freq_limit,
            freq_ramp:          freq_ramp,
            freq_dramp:         freq_dramp,
            vib_strength:       vib_strength,
            vib_speed:          vib_speed,
            arpeggiator_mod:    arpeggiator_mod,
            arpeggiator_speed:  arpeggiator_speed,
            duty:               duty,
            duty_ramp:          duty_ramp,
            repeat_speed:       repeat_speed,
            pha_offset:         pha_offset,
            pha_ramp:           pha_ramp,
            lpf_freq:           lpf_freq,
            lpf_ramp:           lpf_ramp,
            lpf_resonance:      lpf_resonance,
            hpf_freq:           hpf_freq,
            hpf_ramp:           hpf_ramp,
            sound_vol:          sound_vol,
            sample_rate:        sample_rate
        }
    }


    /** Deserialise this instance from a JSON string. */
    public function fromJson(json:String):SfxrParams {
        var o:Dynamic = haxe.Json.parse(json);
        return this.fromObj(o);
    }

    /** Serialise this instance to a JSON string. */
    public function toJson(?indent:String = '  '):String {
        return haxe.Json.stringify(this.toObj(), null, indent);
    }

    // ── Presets ───────────────────────────────────────────────────

    public function laserShoot():SfxrParams {
        wave_type = Std.int(Math.random() * 3);
        if (wave_type == SfxrWave.SINE && Math.random() < 0.5)
            wave_type = Std.int(Math.random() * 2);
        if (Math.random() < 0.33) {
            base_freq  = 0.3 + Math.random() * 0.6;
            freq_limit = Math.random() * 0.1;
            freq_ramp  = -0.35 - Math.random() * 0.3;
        } else {
            base_freq  = 0.5 + Math.random() * 0.5;
            freq_limit = base_freq - 0.2 - Math.random() * 0.6;
            if (freq_limit < 0.2) freq_limit = 0.2;
            freq_ramp  = -0.15 - Math.random() * 0.2;
        }
        if (wave_type == SfxrWave.SAWTOOTH) duty = 1;
        if (Math.random() < 0.5) {
            duty      = Math.random() * 0.5;
            duty_ramp = Math.random() * 0.2;
        } else {
            duty      = 0.4 + Math.random() * 0.5;
            duty_ramp = -Math.random() * 0.7;
        }
        env_attack  = 0;
        env_sustain = 0.1 + Math.random() * 0.2;
        env_decay   = Math.random() * 0.4;
        if (Math.random() < 0.5) env_punch = Math.random() * 0.3;
        if (Math.random() < 0.33) {
            pha_offset = Math.random() * 0.2;
            pha_ramp   = -Math.random() * 0.2;
        }
        hpf_freq = Math.random() * 0.3;
        return this;
    }

    public function explosion():SfxrParams {
        wave_type = SfxrWave.NOISE;
        if (Math.random() < 0.5) {
            base_freq  = (0.1 + Math.random() * 0.4) * (0.1 + Math.random() * 0.4);
            freq_ramp  = -0.1 + Math.random() * 0.4;
        } else {
            base_freq  = (0.2 + Math.random() * 0.7) * (0.2 + Math.random() * 0.7);
            freq_ramp  = -0.2 - Math.random() * 0.2;
        }
        if (Math.random() < 0.2) freq_ramp = 0;
        if (Math.random() < 0.5) repeat_speed = 0.3 + Math.random() * 0.5;
        env_attack  = 0;
        env_sustain = 0.1 + Math.random() * 0.3;
        env_decay   = Math.random() * 0.5;
        env_punch   = 0.2 + Math.random() * 0.6;
        if (Math.random() < 0.5) {
            pha_offset = -0.3 + Math.random() * 0.9;
            pha_ramp   = -Math.random() * 0.3;
        }
        if (Math.random() < 0.5) {
            vib_strength = Math.random() * 0.7;
            vib_speed    = Math.random() * 0.6;
        }
        if (Math.random() < 0.33) {
            arpeggiator_speed = 0.6 + Math.random() * 0.3;
            arpeggiator_mod   = 0.8 - Math.random() * 1.6;
        }
        return this;
    }

    public function hitHurt():SfxrParams {
        wave_type = Std.int(Math.random() * 3);
        if (wave_type == SfxrWave.SINE)     wave_type = SfxrWave.NOISE;
        if (wave_type == SfxrWave.SQUARE)   duty = Math.random() * 0.6;
        if (wave_type == SfxrWave.SAWTOOTH) duty = 1;
        base_freq  = 0.2 + Math.random() * 0.6;
        freq_ramp  = -0.3 - Math.random() * 0.4;
        env_attack  = 0;
        env_sustain = Math.random() * 0.1;
        env_decay   = 0.1 + Math.random() * 0.2;
        if (Math.random() < 0.5) hpf_freq = Math.random() * 0.3;
        return this;
    }

    public function pickupCoin():SfxrParams {
        wave_type     = SfxrWave.SAWTOOTH;
        base_freq   = 0.4 + Math.random() * 0.5;
        env_attack  = 0;
        env_sustain = Math.random() * 0.1;
        env_decay   = 0.1 + Math.random() * 0.4;
        env_punch   = 0.3 + Math.random() * 0.3;
        if (Math.random() < 0.5) {
            arpeggiator_speed = 0.5 + Math.random() * 0.2;
            arpeggiator_mod   = 0.2 + Math.random() * 0.4;
        }
        return this;
    }

    public function powerUp():SfxrParams {
        if (Math.random() < 0.5) { wave_type = SfxrWave.SAWTOOTH; duty = 1; }
        else duty = Math.random() * 0.6;
        base_freq = 0.2 + Math.random() * 0.3;
        if (Math.random() < 0.5) {
            freq_ramp    = 0.1 + Math.random() * 0.4;
            repeat_speed = 0.4 + Math.random() * 0.4;
        } else {
            freq_ramp = 0.05 + Math.random() * 0.2;
            if (Math.random() < 0.5) {
                vib_strength = Math.random() * 0.7;
                vib_speed    = Math.random() * 0.6;
            }
        }
        env_attack  = 0;
        env_sustain = Math.random() * 0.4;
        env_decay   = 0.1 + Math.random() * 0.4;
        return this;
    }

}
