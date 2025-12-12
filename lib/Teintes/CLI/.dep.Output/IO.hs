module ToneMap.Cli.Output.IO where

import ToneMap.Core.Output.Domain ( CharGrid, Pos, PositionMap )
import System.IO ( Handle, hFlush, hPutChar, hPutStr, hPutStrLn )
import Control.Concurrent ( threadDelay )



{- FIX
Puting data to sreen in a reliable way is no trivial task.
So far there are two main problems, the first being frame rate. It cannot be
too fast nor too slow.
The second problem is, poor rendering performance using the per char rendering
strategy.
-}

{- TODO
Print character map line by line in order to improve rendering performance
  Replace PositionMap parameter with CharGrid (this makes printing string easier)
-}
hPutCharGrid :: Handle -> CharGrid -> IO ()
hPutCharGrid hdl cg = do
  sequence_ [hPutStrLn hdl s | s <- cg]
  hFlush hdl
  threadDelay 1666667

hPutPositionMap :: Handle -> PositionMap -> IO ()
hPutPositionMap hdl pm = do
  sequence_ [hPutCharAt hdl p c | (p,c) <- pm]
  hFlush hdl

hPutCharAt :: Handle -> Pos -> Char -> IO ()
hPutCharAt hdl p c = do
  hGoto hdl p
  hPutChar hdl c

hGoto :: Handle -> Pos -> IO ()
hGoto hdl (x,y) = hPutStr hdl ("\ESC[" ++ show y ++ ";" ++ show x ++ "H")

hClear :: Handle -> IO ()
hClear hdl = do
  hPutStr hdl "\ESC[2J"
  hFlush hdl
