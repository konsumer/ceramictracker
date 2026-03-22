import ceramic.Color;

class Theme {
    public static var mainFg     = Color.WHITE;
    public static var mainBg     = Color.fromRGB(0x1a, 0x1a, 0x2e);
    public static var dimFg      = Color.fromRGB(0x55, 0x55, 0x88);  // muted text (empty rows)
    public static var rowNumFg   = Color.fromRGB(0x44, 0x44, 0x77);  // row number column
    public static var cursorFg   = Color.RED;  // text on cursor
    public static var cursorBg   = Color.fromRGB(0xff, 0xff, 0x00);  // cursor highlight (yellow)
    public static var playBarFg  = Color.fromRGB(0xff, 0xff, 0xff);  // text on playhead row
    public static var playBarBg  = Color.fromRGB(0x22, 0x44, 0x88);  // playhead row highlight (blue)

}