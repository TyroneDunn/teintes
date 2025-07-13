{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.Input.InterpreterSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Croquis.Input.Interpreter ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Core.Input.Language ( assignInput, startListening, stopListening )
import Test.Hspec ( Spec, describe, it )
import System.IO ( stdin )

spec :: Spec
spec = do
  describe "interpretInputAssignmentL" do
    it "should log input assignment interpretation" do
      interpretInputAssignmentL (assignInput stdin)

  describe "interpretInputControlL" do
    it "should log start listening input control interpretation" do
      interpretInputControlL startListening
      return ()

    it "should log stop listening input control interpretation" do
      interpretInputControlL stopListening
      return ()
