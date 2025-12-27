{{
+-------------- DMX driver test -----------------------------------------------------------------------------------+
Make it possible to configure up to 10 fixtures using the serial terminal.
provide functions to start and stop the DMX stream and change parameters on the fly. (addressing, colors, ...)
Should be possible to provide HEX colors (Support only RGBW drivers for now)

Step 2: reading a dmx stream, decoding the parameters (visualising them), changing the parameters and spitting it back out.
}}

CON

    'we're using the demo board clocked at 80 MHz
    _clkmode = xtal1 + pll16x
    _xinfreq = 5_000_000

    MAX_FIXTURES = 10
    'Offsets of a fixture structure
    F_NAME = 0
    F_CHANNEL_ADDRESS = 16
    F_RGBW_COLOR = 18
    

    FIXTURE_OFFSET = F_RGBW_COLOR + 4 
    FIXTURE_SPACE = MAX_FIXTURES*FIXTURE_OFFSET

VAR

    long    semID
    byte    fixtures[FIXTURE_SPACE]


OBJ

    ser : "Parallax Serial Terminal"
    dmx : "JZ dmx driver"


PUB main | dec, value, i, j, k

    ' ser.start(115200)

    'Initialising the DMX driver in another cog
    dmx.start


    ' ser.Clear
    ' ser.Str(String("Press ENTER to start", ser#NL))
    ' ser.CharIn      ' blocks until user presses a key

    repeat

        ' ser.Str(String(ser#NL, ser#NL))
        ' ser.Str(String("+++ DMXdriver +++"))
        ' ser.Str(String(ser#NL, ser#NL))
        ' ser.Str(String("How many fixtures would you like to address? 1-10", ser#NL))
        ' dec := ser.DecIn
        ' bytefill(@fixtures, 0, dec*FIXTURE_OFFSET) ' Memory should be cleared for the number of requested fixtures
        ' repeat k from 0 to dec-1 
        '     ser.Str(String(ser#NL))
        '     ser.Str(String("What name should the fixture get?", ser#NL))
        '     ser.StrInMax(@RGBWdriver,15)
        '     ser.Str(String(ser#NL, "address?", ser#NL))
        '     value := ser.DecIn
        '     byte[@RGBWdriver][F_CHANNEL_ADDRESS + 1] := (value >> 8) & $FF
        '     byte[@RGBWdriver][F_CHANNEL_ADDRESS + 2] := value & $FF
        '     ser.Str(String(ser#NL, "choose the color in HEX format?", ser#NL))
        '     ser.Str(String("#"))
        '     value := ser.HexIn
        '     byte[@RGBWdriver][F_RGBW_COLOR+3] := value & $FF
        '     byte[@RGBWdriver][F_RGBW_COLOR+2] := (value >> 8) & $FF
        '     byte[@RGBWdriver][F_RGBW_COLOR+1] := (value >> 16) & $FF

        '     ser.Str(String(ser#NL, ser#NL))
        '     ser.Str(String("Adding fixture #"))
        '     ser.dec(k+1)
        '     ser.Str(String(", "))
        '     ser.Str(@RGBWdriver)
        '     ser.Str(String(ser#NL, "with address: "))
        '     value := (byte[@RGBWdriver][F_CHANNEL_ADDRESS + 1] << 8) | byte[@RGBWdriver][F_CHANNEL_ADDRESS + 2]
        '     ser.dec(value)
        '     ser.Str(String(ser#NL, "and RGBW values: "))
        '     repeat i from 0 to 3
        '         ser.dec(byte[@RGBWdriver][FIXTURE_OFFSET - 3 + i])
        '         if i < 3
        '             ser.str(String(","))
                
        '         'immemdiately putting the channels on the DMX frame
        '         dmx.putBuffer(value+i, byte[@RGBWdriver][FIXTURE_OFFSET - 3 + i])


        '     'moving the filled template to the right place in memory
        '     bytemove(@fixtures+((k-1)*FIXTURE_OFFSET), @RGBWdriver, FIXTURE_OFFSET)
        '     ' ser.Str(String(ser#NL))
        '     ' repeat i from 0 to DMX_FRAME-1
        '     '     ser.str(String("index: "))
        '     '     ser.dec(i)
        '     '     ser.str(String(" "))
        '     '     ser.hex(dmxOut[i], 2)
        '     '     ser.Str(String(ser#NL))

        '     ser.Str(String(ser#NL))
 
        ' dmx.putActive
        
        dmx.putReceive




DAT

    RGBWdriver  byte    "               ",0     'Name of the fixture
                word    0                       'address
                byte    0,0,0,0                 'RGBW
