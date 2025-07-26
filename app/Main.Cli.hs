module Main ( main ) where

import ToneMap.Core.App ( Model(..), configureStdCli, runUpdate, writeChan )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )

main :: IO ()
main = do
  runtime@(Runtime eventChan _) <- newRuntime
  initialiseApp eventChan
  runUpdate (interpretEffectL runtime) initialModel eventChan
    where
      initialiseApp eventChan = writeChan eventChan configureStdCli
      initialModel = Model
