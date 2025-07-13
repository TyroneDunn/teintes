module Main where

import ToneMap.Core.App
  ( Model(..)
  , (<+)
  , updateLoop
  , provideStdInitSequence )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Concurrent.Chan ( newChan )

main :: IO ()
main = do
  putStrLn "[INFO] - Croquis Interpreter Main Loop"
  eventChan <- newChan
  eventChan <+ provideStdInitSequence
  updateLoop interpretEffectL Model eventChan 
