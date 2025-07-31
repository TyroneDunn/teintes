module Main ( main ) where

import ToneMap.Core.App ( Model(..), configureStdCli, runUpdate, writeChan )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import ToneMap.Cli.Runtime ( Runtime(..), newRuntime )

import Brick ( App(..), customMain )
import Brick.BChan ( newBChan, writeBChan )

main :: IO ()
main = do
  uiChan <- newBChan 10
  runtime@(Runtime eventChan _) <- newRuntime
  initialiseApp eventChan
  runUpdate (interpretEffectL runtime) Model eventChan
    where
      initialiseApp eventChan = writeChan eventChan configureStdCli
