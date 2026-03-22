import ceramic.Key;
import ceramic.KeyCode;
import ceramic.Quad;
import ceramic.Scene;
import ceramic.Sound;
import ceramic.Text;

class TrackerScene extends Scene {

    // ── Layout constants ───────────────────────────────────────────
    static inline var FONT_SIZE:Int = 13;
    static inline var PAD_X:Float   = 6;
    static inline var PAD_Y:Float   = 6;
    static inline var NUM_COLS:Int  = 23; // 1 note + 22 hex params

    // Derived from font at runtime (set in create())
    var charW:Float  = 8;   // monospace advance width in pixels
    var lineH:Float  = 16;  // line height in pixels

    // ── State ──────────────────────────────────────────────────────
    var pattern:Array<Array<SfxrParams>> = [];
    var bpm:Float = 120;
    var cursorRow:Int = 0;    // which row (0..numRows-1)
    var cursorCol:Int = 0;    // which column (0=note, 1-22=param)
    var playing:Bool = false;
    var playHeadPos:Int = 0;
    var beatTimer:Float = 0;  // seconds accumulated since last beat
    var currentSound:Sound = null;

    // ── Visual nodes ───────────────────────────────────────────────
    var rowTexts:Array<Text> = [];
    var playheadQuad:Quad;
    var cursorQuad:Quad;
    var cursorText:Text;

    // ── Ceramic lifecycle ──────────────────────────────────────────

    override function preload() {
        assets.add(Fonts.ATKYNSON_MONO);
    }

    override function create() {
        // Mock song data — 1 track, 16 rows
        pattern = [];
        var track:Array<SfxrParams> = [];
        for (i in 0...16) {
            var p = new SfxrParams();
            if (i % 4 == 0) p.explosion();
            track.push(p);
        }
        pattern.push(track);

        var font = assets.font(Fonts.ATKYNSON_MONO);

        // Measure monospace character advance at our render size
        var sizeFactor = FONT_SIZE / font.pointSize;
        var spaceGlyph = font.chars.get(' '.code);
        if (spaceGlyph != null) charW = spaceGlyph.xAdvance * sizeFactor;
        lineH = font.lineHeight * sizeFactor;

        // Background — depth 1
        var bg = new Quad();
        bg.color = Theme.mainBg;
        bg.size(screen.width, screen.height);
        bg.pos(0, 0);
        bg.depth = 1;
        add(bg);

        // Playhead quad — depth 2, above bg, below text
        playheadQuad = new Quad();
        playheadQuad.color = Theme.playBarBg;
        playheadQuad.size(screen.width, lineH);
        playheadQuad.pos(0, PAD_Y);
        playheadQuad.visible = false;
        playheadQuad.depth = 2;
        add(playheadQuad);

        // Row text nodes — depth 3, above playhead
        var numRows = pattern[0].length;
        for (r in 0...numRows) {
            var t = new Text();
            t.font = font;
            t.pointSize = FONT_SIZE;
            t.color = Theme.mainFg;
            t.anchor(0, 0);
            t.pos(PAD_X, PAD_Y + r * lineH);
            t.depth = 3;
            add(t);
            rowTexts.push(t);
        }

        // Cursor quad — depth 4, above row text
        cursorQuad = new Quad();
        cursorQuad.color = Theme.cursorBg;
        cursorQuad.depth = 4;
        add(cursorQuad);

        // Cursor text — depth 5, on top of everything
        cursorText = new Text();
        cursorText.font = font;
        cursorText.pointSize = FONT_SIZE;
        cursorText.color = Theme.cursorFg;
        cursorText.anchor(0, 0);
        cursorText.depth = 5;
        add(cursorText);

        app.input.onKeyDown(this, onKeyDown);

        redraw();
    }

    // ── Rendering ──────────────────────────────────────────────────

    function redraw() {
        var track = pattern[0];
        for (r in 0...track.length) {
            var cols = getRowCols(track[r]);
            var rowNum = StringTools.hex(r, 2).toUpperCase();
            rowTexts[r].content = rowNum + ' ' + cols.join(' ');
            rowTexts[r].color = (r == playHeadPos && playing) ? Theme.playBarFg : Theme.mainFg;
        }
        // Position playhead quad behind the active row
        if (playing) {
            var y = PAD_Y + playHeadPos * lineH;
            playheadQuad.pos(0, y);
            playheadQuad.size(screen.width, lineH);
            playheadQuad.visible = true;
        } else {
            playheadQuad.visible = false;
        }
        updateCursor();
    }

    // Returns display strings for each of the NUM_COLS columns
    function getRowCols(p:SfxrParams):Array<String> {
        var midiNote = Std.int(p.base_freq * 0x7F);
        return [
            midiToNoteName(midiNote),           // col 0  — note
            waveTypeName(p.wave_type),                             // col 1  — wave type
            StringTools.hex(getParamByte(p, 2), 2).toLowerCase(), // col 2
            StringTools.hex(getParamByte(p, 3), 2).toLowerCase(), // col 3
            StringTools.hex(getParamByte(p, 4), 2).toLowerCase(), // col 4
            StringTools.hex(getParamByte(p, 5), 2).toLowerCase(), // col 5
            StringTools.hex(getParamByte(p, 6), 2).toLowerCase(), // col 6
            StringTools.hex(getParamByte(p, 7), 2).toLowerCase(), // col 7
            StringTools.hex(getParamByte(p, 8), 2).toLowerCase(), // col 8
            StringTools.hex(getParamByte(p, 9), 2).toLowerCase(), // col 9
            StringTools.hex(getParamByte(p,10), 2).toLowerCase(), // col 10
            StringTools.hex(getParamByte(p,11), 2).toLowerCase(), // col 11
            StringTools.hex(getParamByte(p,12), 2).toLowerCase(), // col 12
            StringTools.hex(getParamByte(p,13), 2).toLowerCase(), // col 13
            StringTools.hex(getParamByte(p,14), 2).toLowerCase(), // col 14
            StringTools.hex(getParamByte(p,15), 2).toLowerCase(), // col 15
            StringTools.hex(getParamByte(p,16), 2).toLowerCase(), // col 16
            StringTools.hex(getParamByte(p,17), 2).toLowerCase(), // col 17
            StringTools.hex(getParamByte(p,18), 2).toLowerCase(), // col 18
            StringTools.hex(getParamByte(p,19), 2).toLowerCase(), // col 19
            StringTools.hex(getParamByte(p,20), 2).toLowerCase(), // col 20
            StringTools.hex(getParamByte(p,21), 2).toLowerCase(), // col 21
            StringTools.hex(getParamByte(p,22), 2).toLowerCase(), // col 22
        ];
    }

    // Position and content of the cursor overlay for the current cell.
    // All positions are derived from character counts * charW so they
    // match the rendered text exactly regardless of font metrics.
    function updateCursor() {
        var p = pattern[0][cursorRow];
        var cols = getRowCols(p);
        var cellStr = cols[cursorCol];

        // Character offsets in the row string: "XX " = 3 chars prefix
        // col 0 (note) = 3 chars,  cols 1-22 (hex) = 2 chars each
        // separator between every col = 1 space
        var charOffset = 3; // skip "XX "
        for (c in 0...cursorCol) {
            charOffset += colChars(c) + 1; // cell chars + space
        }

        var x = PAD_X + charOffset * charW;
        var y = PAD_Y + cursorRow * lineH;
        var w = colChars(cursorCol) * charW;
        var h = lineH;

        cursorQuad.pos(x, y);
        cursorQuad.size(w, h);

        cursorText.content = cellStr;
        cursorText.pos(x, y);
    }

    // Number of characters in a column (not counting the trailing space)
    static function colChars(col:Int):Int {
        return (col == 0 || col == 1) ? 3 : 2; // note + wave = 3 chars, hex = 2 chars
    }

    // ── Input ──────────────────────────────────────────────────────

    function onKeyDown(key:Key) {
        var numRows = pattern[0].length;
        switch (key.keyCode) {
            case KeyCode.SPACE:
                togglePlay();
            case KeyCode.UP:
                cursorRow = (cursorRow - 1 + numRows) % numRows;
                redraw();
            case KeyCode.DOWN:
                cursorRow = (cursorRow + 1) % numRows;
                redraw();
            case KeyCode.LEFT:
                cursorCol = (cursorCol - 1 + NUM_COLS) % NUM_COLS;
                redraw();
            case KeyCode.RIGHT:
                cursorCol = (cursorCol + 1) % NUM_COLS;
                redraw();
            case _:
                if (cursorCol == 0) {
                    handleNoteKey(key);
                } else if (cursorCol == 1) {
                    handleWaveKey(key);
                } else {
                    handleHexKey(key);
                }
        }
    }

    function togglePlay() {
        playing = !playing;
        if (playing) {
            // Reset timer so first note fires immediately on next update()
            beatTimer = beatInterval();
            redraw(); // show playhead quad right away
        } else {
            stopCurrentSound();
            redraw();
        }
    }

    inline function beatInterval():Float {
        return (60.0 / bpm) / 4.0;
    }

    function triggerRow(row:Int) {
        var p = pattern[0][row];
        if (p.base_freq <= 0) return;
        stopCurrentSound();
        currentSound = Sfxr.generate(p);
        currentSound.play();
    }

    function stopCurrentSound() {
        if (currentSound != null) {
            currentSound.destroy();
            currentSound = null;
        }
    }

    // Piano keyboard layout across two QWERTY rows:
    //
    //  Number row (black): 2  3     5  6  7
    //  Upper row  (white): Q  W  E  R  T  Y  U   = C D E F G A B  (octave 5)
    //
    //  Home row   (black): S  D     G  H  J
    //  Lower row  (white): Z  X  C  V  B  N  M   = C D E F G A B  (octave 4)
    //
    //  Delete/Backspace clears the note
    function handleNoteKey(key:Key) {
        var note = -1;
        var lo = 4 * 12; // octave 4 — Z row
        var hi = 5 * 12; // octave 5 — Q row
        switch (key.keyCode) {
            // Lower octave — white keys (Z row)
            case KeyCode.KEY_Z: note = lo + 0;  // C
            case KeyCode.KEY_X: note = lo + 2;  // D
            case KeyCode.KEY_C: note = lo + 4;  // E
            case KeyCode.KEY_V: note = lo + 5;  // F
            case KeyCode.KEY_B: note = lo + 7;  // G
            case KeyCode.KEY_N: note = lo + 9;  // A
            case KeyCode.KEY_M: note = lo + 11; // B
            // Lower octave — black keys (home row, between Z whites)
            case KeyCode.KEY_S: note = lo + 1;  // C#
            case KeyCode.KEY_D: note = lo + 3;  // D#
            case KeyCode.KEY_G: note = lo + 6;  // F#
            case KeyCode.KEY_H: note = lo + 8;  // G#
            case KeyCode.KEY_J: note = lo + 10; // A#
            // Upper octave — white keys (Q row)
            case KeyCode.KEY_Q: note = hi + 0;  // C
            case KeyCode.KEY_W: note = hi + 2;  // D
            case KeyCode.KEY_E: note = hi + 4;  // E
            case KeyCode.KEY_R: note = hi + 5;  // F
            case KeyCode.KEY_T: note = hi + 7;  // G
            case KeyCode.KEY_Y: note = hi + 9;  // A
            case KeyCode.KEY_U: note = hi + 11; // B
            // Upper octave — black keys (number row, between Q whites)
            case KeyCode.KEY_2: note = hi + 1;  // C#
            case KeyCode.KEY_3: note = hi + 3;  // D#
            case KeyCode.KEY_5: note = hi + 6;  // F#
            case KeyCode.KEY_6: note = hi + 8;  // G#
            case KeyCode.KEY_7: note = hi + 10; // A#
            // Clear
            case KeyCode.DELETE:    note = 0;
            case KeyCode.BACKSPACE: note = 0;
            case _:
        }
        if (note < 0) return;
        note = Std.int(Math.min(note, 0x7F));
        pattern[0][cursorRow].base_freq = note / 0x7F;
        redraw();
    }

    // Wave type selection: keys 0-3 map directly to SQR/SAW/SIN/NOI
    function handleWaveKey(key:Key) {
        var wave = -1;
        switch (key.keyCode) {
            case KeyCode.KEY_1: wave = 0;
            case KeyCode.KEY_2: wave = 1;
            case KeyCode.KEY_3: wave = 2;
            case KeyCode.KEY_4: wave = 3;
            case _:
        }
        if (wave < 0) return;
        pattern[0][cursorRow].wave_type = wave;
        redraw();
    }

    static function waveTypeName(wave:Int):String {
        return switch (wave) {
            case 0: 'SQR';
            case 1: 'SAW';
            case 2: 'SIN';
            case 3: 'NOI';
            case _: '???';
        };
    }

    // Hex nibble entry: typed digit shifts in from the right (like a pocket calculator)
    function handleHexKey(key:Key) {
        var nibble = -1;
        switch (key.keyCode) {
            case KeyCode.KEY_0: nibble = 0x0;
            case KeyCode.KP_0:  nibble = 0x0;
            case KeyCode.KEY_1: nibble = 0x1;
            case KeyCode.KP_1:  nibble = 0x1;
            case KeyCode.KEY_2: nibble = 0x2;
            case KeyCode.KP_2:  nibble = 0x2;
            case KeyCode.KEY_3: nibble = 0x3;
            case KeyCode.KP_3:  nibble = 0x3;
            case KeyCode.KEY_4: nibble = 0x4;
            case KeyCode.KP_4:  nibble = 0x4;
            case KeyCode.KEY_5: nibble = 0x5;
            case KeyCode.KP_5:  nibble = 0x5;
            case KeyCode.KEY_6: nibble = 0x6;
            case KeyCode.KP_6:  nibble = 0x6;
            case KeyCode.KEY_7: nibble = 0x7;
            case KeyCode.KP_7:  nibble = 0x7;
            case KeyCode.KEY_8: nibble = 0x8;
            case KeyCode.KP_8:  nibble = 0x8;
            case KeyCode.KEY_9: nibble = 0x9;
            case KeyCode.KP_9:  nibble = 0x9;
            case KeyCode.KEY_A: nibble = 0xa;
            case KeyCode.KEY_B: nibble = 0xb;
            case KeyCode.KEY_C: nibble = 0xc;
            case KeyCode.KEY_D: nibble = 0xd;
            case KeyCode.KEY_E: nibble = 0xe;
            case KeyCode.KEY_F: nibble = 0xf;
            case _:
        }
        if (nibble < 0) return;

        var p = pattern[0][cursorRow];
        var cur = getParamByte(p, cursorCol);
        // Low nibble of cur becomes high nibble of result, new nibble goes in low position
        var next = ((cur & 0x0F) << 4) | (nibble & 0x0F);
        setParamByte(p, cursorCol, next);
        redraw();
    }

    // ── Param accessors by column index (integer 0x00-0xFF) ────────
    // 0-1 floats map linearly to 0x00-0xFF.
    // -1 to 1 floats map to 0x00-0xFF with 0x80 as zero.
    // wave_type (0-3 int) maps to 0x00-0xFF in 4 steps (0x40 each).

    static inline function f01toByte(v:Float):Int
        return Math.round(Math.min(Math.max(v, 0.0), 1.0) * 0xFF);

    static inline function f11toByte(v:Float):Int
        return Math.round(Math.min(Math.max((v + 1.0) * 0.5, 0.0), 1.0) * 0xFF);

    static inline function byteToF01(b:Int):Float
        return b / 0xFF;

    static inline function byteToF11(b:Int):Float
        return (b / 0xFF) * 2.0 - 1.0;

    function getParamByte(p:SfxrParams, col:Int):Int {
        return switch (col) {
            case 1:  0; // wave_type handled separately
            case 2:  f01toByte(p.env_attack);
            case 3:  f01toByte(p.env_sustain);
            case 4:  f01toByte(p.env_punch);
            case 5:  f01toByte(p.env_decay);
            case 6:  f01toByte(p.freq_limit);
            case 7:  f11toByte(p.freq_ramp);
            case 8:  f11toByte(p.freq_dramp);
            case 9:  f01toByte(p.vib_strength);
            case 10: f01toByte(p.vib_speed);
            case 11: f11toByte(p.arpeggiator_mod);
            case 12: f01toByte(p.arpeggiator_speed);
            case 13: f01toByte(p.duty);
            case 14: f11toByte(p.duty_ramp);
            case 15: f01toByte(p.repeat_speed);
            case 16: f11toByte(p.pha_offset);
            case 17: f11toByte(p.pha_ramp);
            case 18: f01toByte(p.lpf_freq);
            case 19: f11toByte(p.lpf_ramp);
            case 20: f01toByte(p.lpf_resonance);
            case 21: f01toByte(p.hpf_freq);
            case 22: f11toByte(p.hpf_ramp);
            case _:  0;
        };
    }

    function setParamByte(p:SfxrParams, col:Int, b:Int) {
        switch (col) {
            case 1:  {} // wave_type handled separately
            case 2:  p.env_attack        = byteToF01(b);
            case 3:  p.env_sustain       = byteToF01(b);
            case 4:  p.env_punch         = byteToF01(b);
            case 5:  p.env_decay         = byteToF01(b);
            case 6:  p.freq_limit        = byteToF01(b);
            case 7:  p.freq_ramp         = byteToF11(b);
            case 8:  p.freq_dramp        = byteToF11(b);
            case 9:  p.vib_strength      = byteToF01(b);
            case 10: p.vib_speed         = byteToF01(b);
            case 11: p.arpeggiator_mod   = byteToF11(b);
            case 12: p.arpeggiator_speed = byteToF01(b);
            case 13: p.duty              = byteToF01(b);
            case 14: p.duty_ramp         = byteToF11(b);
            case 15: p.repeat_speed      = byteToF01(b);
            case 16: p.pha_offset        = byteToF11(b);
            case 17: p.pha_ramp          = byteToF11(b);
            case 18: p.lpf_freq          = byteToF01(b);
            case 19: p.lpf_ramp          = byteToF11(b);
            case 20: p.lpf_resonance     = byteToF01(b);
            case 21: p.hpf_freq          = byteToF01(b);
            case 22: p.hpf_ramp          = byteToF11(b);
        }
    }

    // ── debugTrack (console dump) ───────────────────────────────────

    function debugTrack(track:Array<SfxrParams>) {
        for (p in track) {
            log.debug(getRowCols(p).join(' '));
        }
    }

    // ── Helpers ────────────────────────────────────────────────────

    static function midiToNoteName(midi:Int):String {
        if (midi <= 0) return '---';
        var noteNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
        var note = noteNames[midi % 12];
        var octave = Std.int(midi / 12);
        return (note.length == 1) ? note + '-' + octave : note + octave;
    }


    override function update(delta:Float) {
        if (!playing) return;
        beatTimer += delta;
        var interval = beatInterval();
        if (beatTimer >= interval) {
            beatTimer -= interval;
            var numRows = pattern[0].length;
            triggerRow(playHeadPos);
            redraw(); // highlight the row currently playing
            playHeadPos = (playHeadPos + 1) % numRows;
        }
    }

    override function destroy() {
        stopCurrentSound();
        super.destroy();
    }
}
