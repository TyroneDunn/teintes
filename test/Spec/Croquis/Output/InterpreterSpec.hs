{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.Output.InterpreterSpec where

import ToneMap.Core.Output.Domain
  ( View(CliView), empty )
import ToneMap.Croquis.Output.Interpreter
  ( interpretOutputAssignmentL
  , interpretOutputControlL )
import ToneMap.Core.Output.Language
  ( assignOutput, putView )
import Test.Hspec
import System.IO ( stdout )

spec :: Spec
spec = do
  describe "interpretOutputAssignmentL" do
    it "should log output assignment interpretation" do
      interpretOutputAssignmentL (assignOutput stdout)

  describe "interpretOutputControlL" do
    it "should log put view output control interpretation" do
      interpretOutputControlL (putView (CliView empty))
      return ()
