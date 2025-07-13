module Main where

import ToneMap.Core.App
  ( Model(..)
  , newChan
  , writeChan
  , updateLoop
  , provideStdInitSequence )
import ToneMap.Croquis.Interpreter ( interpretEffectL )

main :: IO ()
main = do
  putStrLn "[INFO] - Croquis Interpreter Main Loop"
  eventChan <- newChan
  writeChan eventChan provideStdInitSequence
  updateLoop interpretEffectL Model eventChan 
