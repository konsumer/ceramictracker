This is a simple music-tracker.

It needs a lot of work, but this gets the basic idea down.

https://github.com/user-attachments/assets/71a9cd0b-d037-4060-b10e-b2fa20b4aca0

The keys are a bit incruitable, but work like this:

```
Note (classic tracker white/black keys)

 2 3   5 6 7
Q W E R T Y U I O P
 S D   G H J
Z X C V B N M

wave-type: 1-4

numeric: hexadecimal (0-f)
```


The numeric fields are this, from [ceramic-sfxr](https://github.com/konsumer/ceramic-sfxr):

```ts
env_attack    = 0.0;
env_sustain   = 0.3;
env_punch     = 0.0;
env_decay     = 0.4;

// Frequency
freq_limit    = 0.0;
freq_ramp     = 0.0;
freq_dramp    = 0.0;

// Vibrato
vib_strength  = 0.0;
vib_speed     = 0.0;

// Arpeggio
arpeggiator_mod       = 0.0;
arpeggiator_speed     = 0.0;

// Square duty
duty          = 0.0;
duty_ramp     = 0.0;

// Repeat
repeat_speed  = 0.0;

// Flanger
pha_offset    = 0.0;
pha_ramp      = 0.0;

// Low-pass filter
lpf_freq      = 1.0;
lpf_ramp      = 0.0;
lpf_resonance = 0.0;

// High-pass filter
hpf_freq      = 0.0;
hpf_ramp      = 0.0;

// Output
sound_vol       = 0.25;
```



