This is a simple music-tracker.

It needs a lot of work, but this gets the basic idea down. You can play wiht it on the web, [here](http://konsumer.js.org/ceramictracker/).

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

BACKSPACE is "delete" (set note/value to 0)
SPACE is play/pause
```


The numeric fields are this, from [ceramic-sfxr](https://github.com/konsumer/ceramic-sfxr). Each of these is `1.0/0xff`.

```ts
env_attack
env_sustain
env_punch
env_decay

// Frequency
freq_limit
freq_ramp
freq_dramp

// Vibrato
vib_strength
vib_speed

// Arpeggio
arpeggiator_mod
arpeggiator_speed

// Square duty
duty
duty_ramp

// Repeat
repeat_speed

// Flanger
pha_offset
pha_ramp

// Low-pass filter
lpf_freq
lpf_ramp
lpf_resonance

// High-pass filter
hpf_freq
hpf_ramp

// Output
sound_vol
```

The order will prbably change, so I can organize them better, and I also don't really like having every value on the screen at once.



