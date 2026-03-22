package;

class SfxrGenerator {

    public static function register():Void {
        SoundGenerator.register({
            id: 'sfxr',
            name: 'Sfxr',
            params: [
                { name: 'wave_type', type: ENUM(['Square', 'Sawtooth', 'Sine', 'Noise']), min: 0, max: 3, defaultValue: 0 },
                { name: 'env_attack', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'env_sustain', type: FLOAT, min: 0, max: 1, defaultValue: 0.3 },
                { name: 'env_punch', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'env_decay', type: FLOAT, min: 0, max: 1, defaultValue: 0.4 },
                { name: 'base_freq', type: FLOAT, min: 0, max: 1, defaultValue: 0.3 },
                { name: 'freq_limit', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'freq_ramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'freq_dramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'vib_strength', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'vib_speed', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'arpeggiator_mod', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'arpeggiator_speed', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'duty', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'duty_ramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'repeat_speed', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'pha_offset', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'pha_ramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'lpf_freq', type: FLOAT, min: 0, max: 1, defaultValue: 1 },
                { name: 'lpf_ramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'lpf_resonance', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'hpf_freq', type: FLOAT, min: 0, max: 1, defaultValue: 0 },
                { name: 'hpf_ramp', type: FLOAT, min: -1, max: 1, defaultValue: 0 },
                { name: 'sound_vol', type: FLOAT, min: 0, max: 1, defaultValue: 0.25 }
            ],
            createParams: function():Dynamic {
                var p = new SfxrParams();
                return p.toObj();
            },
            generate: function(params:Dynamic):ceramic.Sound {
                var p = new SfxrParams();
                p.fromObj(params);
                return Sfxr.generate(p);
            }
        });
    }

}
