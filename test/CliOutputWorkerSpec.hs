{-# LANGUAGE BlockArguments #-}
module CliOutputWorkerSpec where

import Test.Hspec
import Test.QuickCheck

import ToneMap.Core.App.Domain ( Error )
import ToneMap.Interpreter.EventChan
import ToneMap.Interpreter.CliOutput.Worker
import Control.Concurrent.MVar
import Control.Concurrent.Chan
import System.IO ( stdout )
import System.Exit

spec :: Spec
spec = do
  describe "newCliOutputWorker" do
    it "should create a new cli output worker" do
      eventChan <- newChan
      eWorker   <- newCliOutputWorker stdout eventChan
      case eWorker of
        Left _ -> do exitWith (ExitFailure 24)
                     return ()
        Right (CliOutputWorker _ reqvar) ->
          return ()

  describe "send display request to CliOutputWorker" do
    it "should return unit" do
      eventChan <- newChan
      eWorker   <- newCliOutputWorker stdout eventChan
      case eWorker of
        Left _ -> do exitWith (ExitFailure 24)
                     return ()
        Right (CliOutputWorker _ reqvar) -> do
          responseVar <- newEmptyMVar
          putMVar reqvar (Display [['T']] responseVar) -- fails with empty CharGrid
          res <- takeMVar responseVar
          res `shouldBe` ()

{- TODO - Define display correctness test
    it "print to handle" do
      eventChan <- newChan
      eWorker   <- newCliOutputWorker stdout eventChan
      putStrLn "mephisto"
      case eWorker of
        Left _ -> do exitWith (ExitFailure 24)
                     return ()
        Right (CliOutputWorker _ reqvar) ->
          do responseVar <- newEmptyMVar
             putMVar reqvar (Display [['T']] responseVar)
             res <- takeMVar responseVar
             res `shouldBe` ()
-}
