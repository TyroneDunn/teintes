module Main where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.EventChan ( (<+) )
import ToneMap.Core.App.Update ( updateLoop )
import ToneMap.Core.App.Language.Event.Scripts ( provideStdInitSequence )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Concurrent.Chan ( newChan )

main :: IO ()
main = do
  putStrLn "[INFO] - Croquis Interpreter Main Loop"
  eventChan <- newChan
  eventChan <+ provideStdInitSequence
  updateLoop interpretEffectL Model eventChan 
