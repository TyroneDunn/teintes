module ToneMap.Cli.Output.IO where

import ToneMap.Core.Output.Domain ( Pos, PositionMap )
import System.IO ( Handle, hFlush, hPutChar, hPutStr, hPutStrLn )

hPutPositionMap :: Handle -> PositionMap -> IO ()
hPutPositionMap hdl pm = do sequence_ [hPutCharAt hdl p c | (p,c) <- pm]
                            hFlush hdl

hPutCharAt :: Handle -> Pos -> Char -> IO ()
hPutCharAt hdl p c = do
  goto hdl p
  hPutChar hdl c

goto :: Handle -> Pos -> IO ()
goto hdl (x,y) = hPutStr hdl ("\ESC[" ++ show y ++ ";" ++ show x ++ "H")

hClear :: Handle -> IO ()
hClear hdl = hPutStr hdl "\ESC[2J"
