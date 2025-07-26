module Main ( main ) where

import ToneMap.Core.App ( Model(..), EventChan, configureStdCli, runUpdate, newChan, writeChan )
import ToneMap.Croquis.Interpreter ( interpretEffectL )

main :: IO ()
main = do
  runtime@(Runtime eventChan _) <- newRuntime
  let interpret = interpretEffectL runtime
  initialiseApp eventChan
  runUpdate interpret initialModel eventChan 


main :: IO ()
main = do
  eventChan <- newChan
  initialiseApp
  runUpdate interpretEffectL initialModel eventChan

initialiseApp :: EventChan -> IO ()
initialiseApp eventChan = writeChan eventChan configureStdCli

initialModel :: Model
initialModel = Model
