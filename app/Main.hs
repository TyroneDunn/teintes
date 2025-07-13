module Main where

import ToneMap.Core.App ( Model(..), initialiseCli, updateLoop, writeChan )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )
--import ToneMap.Croquis.Interpreter ( interpretEffectL )

main :: IO ()
main = do
  runtime@(Runtime eventChan _) <- newRuntime
  writeChan eventChan initialiseCli
  updateLoop (interpretEffectL runtime) Model eventChan 
