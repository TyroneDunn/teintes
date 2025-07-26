module Main ( main ) where

import ToneMap.Core.App ( Model(..), EventChan, configureStdCli, runUpdate, writeChan )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )

main :: IO ()
main = do
  runtime@(Runtime eventChan _) <- newRuntime
  let interpret = interpretEffectL runtime
  initialiseApp eventChan
  runUpdate interpret initialModel eventChan 

initialiseApp :: EventChan -> IO ()
initialiseApp eventChan = writeChan eventChan configureStdCli

initialModel :: Model
initialModel = Model
