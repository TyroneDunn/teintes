module Main where

import ToneMap.Core.App
  ( Model(..)
  , provideStdInitSequence 
  , updateLoop
  , writeChan )
  
--import ToneMap.Croquis.Interpreter ( interpretEffectL )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )

main :: IO ()
main = do
  putStrLn "[DEBUG] - Main - Cli Interpreter Update Loop"
  runtime@(Runtime eventChan _) <- newRuntime
  writeChan eventChan provideStdInitSequence
  updateLoop (interpretEffectL runtime) Model eventChan 
