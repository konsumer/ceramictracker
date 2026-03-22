package; // updated

import ceramic.Scene;
import ceramic.Sound;
import ceramic.Text;

using TrackerData;

class TrackerScene extends Scene {
    var state:TrackerState;
    var text:Text;



    override function preload() {
        assets.add(Fonts.ATKYNSON_MONO);
    }

    override function create() {
        SfxrGenerator.register();
        state = TrackerData.createState(8, 64);
        
        for (t in 0...4) {
            for (i in 0...16) {
                TrackerData.addNote(state, t, i * 4, 4);
            }
        }

        text = new Text();
        text.font = assets.font(Fonts.ATKYNSON_MONO);
        text.color = Theme.mainFg;
        text.pointSize = 12;
        text.anchor(0, 0);
        text.pos(5, 5);
    }

    function updateText():Void {
        var lines = new Array<String>();
        
        // Header
        var header = '   ';
        for (t in 0...state.numTracks) {
            var trackData = state.patterns[state.currentPattern].tracks[t];
            var gen = SoundGenerator.get(trackData.generatorId);
            var name = gen != null ? gen.name : '???';
            header += ' | ' + StringTools.lpad(name, ' ', 17);
        }
        lines.push(header);

        // Rows
        for (row in 0...state.numRows) {
            var line = StringTools.hex(row, 2).toUpperCase() + '  ';
            
            for (track in 0...state.numTracks) {
                var note = TrackerData.getNote(state, track, row);
                
                if (note != null) {
                    var noteStr = getNoteName(note.params);
                    var params = new Array<String>();
                    for (i in 0...5) {
                        params.push(toHex2(i));
                    }
                    var col = StringTools.lpad(noteStr, ' ', 3) + ' ' + params.join(' ');
                    line += '| ' + StringTools.lpad(col, ' ', 18);
                } else {
                    line += '| ' + StringTools.lpad('--- 00 00 00 00 00', ' ', 18);
                }
            }
            lines.push(line);
        }

        text.content = lines.join('\n');
    }

    function getNoteName(params:Dynamic):String {
        var freq = Reflect.field(params, 'base_freq');
        if (freq == null) return '---';
        var f:Float = freq;
        if (f <= 0) return '---';
        
        var semitone = Std.int(f * 48);
        var note = semitone % 12;
        var octave = Std.int(semitone / 12);
        
        var notes = ['C-', 'C#', 'D-', 'D#', 'E-', 'F-', 'F#', 'G-', 'G#', 'A-', 'A#', 'B-'];
        if (note < 0 || note >= 12 || octave < 0 || octave > 8) return '---';
        return notes[note] + octave;
    }

    function toHex2(v:Dynamic):String {
        if (v == null) return '00';
        var f:Float = v;
        var i = Std.int(f * 255);
        if (i < 0) i = 0;
        if (i > 255) i = 255;
        return StringTools.hex(i, 2).toUpperCase();
    }

    override function update(delta:Float) {
        updateText();
    }
}
