package;

import ceramic.Scene;
import ceramic.Sound;
import elements.Im;
import elements.LabelPosition;
import elements.ScrollbarVisibility;

class MainScene extends Scene {

    var params:SfxrParams;
    var currentSound:Sound = null;

    static inline var PAD:Float     = 6;
    static inline var LABEL_W:Float = 100;

    override function create() {
        params = new SfxrParams();
        params.pickupCoin();
        playSound();

    }

    override function update(delta:Float) {
        drawUI();
    }

    // ── Sound ──────────────────────────────────────────────────────

    function playSound():Void {
        if (currentSound != null) { currentSound.destroy(); currentSound = null; }
        currentSound = Sfxr.generate(params);
        currentSound.play();
    }

    // ── UI ─────────────────────────────────────────────────────────

    function drawUI():Void {

        final sw    = screen.width;
        final sh    = screen.height;

        // ── Row 1: wave selector + presets ───────────────────────
        final row1W = sw - PAD * 2;
        var winBar = Im.begin('Row1', row1W, 34);
        Im.position(PAD, PAD);
        Im.header(false);
        Im.expanded();

        Im.beginRow();
        Im.flex(2);
        Im.beginChangeCheck();
        Im.select(Im.int(params.wave_type), ['Square', 'Sawtooth', 'Sine', 'Noise']);
        if (Im.endChangeCheck()) playSound();
        Im.flex(1);
        if (Im.button('Pickup/Coin'))  { params = new SfxrParams(); params.pickupCoin();  playSound(); }
        Im.flex(1);
        if (Im.button('Laser/Shoot'))  { params = new SfxrParams(); params.laserShoot();  playSound(); }
        Im.flex(1);
        if (Im.button('Explosion'))    { params = new SfxrParams(); params.explosion();   playSound(); }
        Im.flex(1);
        if (Im.button('Power Up'))     { params = new SfxrParams(); params.powerUp();     playSound(); }
        Im.flex(1);
        if (Im.button('Hit/Hurt'))     { params = new SfxrParams(); params.hitHurt();     playSound(); }
        Im.flex(1);
        if (Im.button('▶ Play'))       playSound();
        Im.flex(1);
        if (Im.button('Randomize'))    { randomize(); playSound(); }
        Im.flex(1);
        if (Im.button('Copy JSON'))    copyParamsJson();
        Im.endRow();

        Im.end();
        if (winBar != null) winBar.viewHeight = 34;

        // ── Two param columns, fill remaining height ──────────────
        final topY  = PAD + 34 + PAD;
        final colH  = sh - topY - PAD;
        final colW  = (sw - PAD * 3) * 0.5;

        // Left column
        var win1 = Im.begin('Col1', colW, colH);
        Im.position(PAD, topY);
        Im.header(false);
        Im.expanded();
        Im.scrollbar(AUTO_ADD);
        Im.labelPosition(LEFT);
        Im.labelWidth(LABEL_W);

        Im.text('Envelope');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Attack',      Im.float(params.env_attack),  0.0, 1.0, 1000);
        Im.slideFloat('Sustain',     Im.float(params.env_sustain), 0.0, 1.0, 1000);
        Im.slideFloat('Punch',       Im.float(params.env_punch),   0.0, 1.0, 1000);
        Im.slideFloat('Decay',       Im.float(params.env_decay),   0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Frequency');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Base',        Im.float(params.base_freq),   0.0,  1.0, 1000);
        Im.slideFloat('Limit',       Im.float(params.freq_limit),  0.0,  1.0, 1000);
        Im.slideFloat('Slide',       Im.float(params.freq_ramp),  -1.0,  1.0, 1000);
        Im.slideFloat('Delta Slide', Im.float(params.freq_dramp), -1.0,  1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Duty (Square wave)');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Duty',        Im.float(params.duty),      0.0,  1.0, 1000);
        Im.slideFloat('Duty Ramp',   Im.float(params.duty_ramp), -1.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Repeat');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Speed',       Im.float(params.repeat_speed), 0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.end();
        if (win1 != null) win1.viewHeight = colH;

        // Right column
        var win2 = Im.begin('Col2', colW, colH);
        Im.position(PAD + colW + PAD, topY);
        Im.header(false);
        Im.expanded();
        Im.scrollbar(AUTO_ADD);
        Im.labelPosition(LEFT);
        Im.labelWidth(LABEL_W);

        Im.text('Vibrato');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Strength',    Im.float(params.vib_strength), 0.0, 1.0, 1000);
        Im.slideFloat('Speed',       Im.float(params.vib_speed),    0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Arpeggio');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Mod',         Im.float(params.arpeggiator_mod),   -1.0, 1.0, 1000);
        Im.slideFloat('Speed',       Im.float(params.arpeggiator_speed),  0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Flanger');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Offset',      Im.float(params.pha_offset), -1.0, 1.0, 1000);
        Im.slideFloat('Ramp',        Im.float(params.pha_ramp),   -1.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Low-pass Filter');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Cutoff',      Im.float(params.lpf_freq),      0.0, 1.0, 1000);
        Im.slideFloat('Ramp',        Im.float(params.lpf_ramp),     -1.0, 1.0, 1000);
        Im.slideFloat('Resonance',   Im.float(params.lpf_resonance), 0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('High-pass Filter');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Cutoff',      Im.float(params.hpf_freq),  0.0,  1.0, 1000);
        Im.slideFloat('Ramp',        Im.float(params.hpf_ramp),  -1.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.space();
        Im.text('Output');
        Im.separator();
        Im.beginChangeCheck();
        Im.slideFloat('Volume',      Im.float(params.sound_vol), 0.0, 1.0, 1000);
        if (Im.endChangeCheck()) playSound();

        Im.end();
        if (win2 != null) win2.viewHeight = colH;

    }

    // ── Helpers ────────────────────────────────────────────────────

    function randomize():Void {
        params.wave_type         = Std.int(Math.random() * 4);
        params.base_freq         = Math.random();
        params.freq_limit        = 0.0;
        params.freq_ramp         = Math.random() * 2.0 - 1.0;
        params.freq_dramp        = Math.random() * 2.0 - 1.0;
        params.vib_strength      = Math.random();
        params.vib_speed         = Math.random();
        params.env_attack        = Math.random();
        params.env_sustain       = Math.random();
        params.env_decay         = Math.random();
        params.env_punch         = Math.random();
        params.arpeggiator_mod   = Math.random() * 2.0 - 1.0;
        params.arpeggiator_speed = Math.random();
        params.duty              = Math.random();
        params.duty_ramp         = Math.random() * 2.0 - 1.0;
        params.repeat_speed      = Math.random();
        params.pha_offset        = Math.random() * 2.0 - 1.0;
        params.pha_ramp          = Math.random() * 2.0 - 1.0;
        params.lpf_freq          = Math.random();
        params.lpf_ramp          = Math.random() * 2.0 - 1.0;
        params.lpf_resonance     = Math.random();
        params.hpf_freq          = Math.random();
        params.hpf_ramp          = Math.random() * 2.0 - 1.0;
    }

    function copyParamsJson():Void {
        var json = params.toJson();
        #if js
        js.Browser.navigator.clipboard.writeText(json);
        #end
        log.success('Params JSON:\n$json');
    }

    override function destroy() {
        if (currentSound != null) { currentSound.destroy(); currentSound = null; }
        super.destroy();
    }

}
