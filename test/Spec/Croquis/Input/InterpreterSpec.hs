{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.Input.InterpreterSpec where

import ToneMap.Croquis.Input.Interpreter ( interpretInputAssignmentL )
import ToneMap.Core.Input.Language ( assignInput )
import ToneMap.Core.App.Domain ( Model(..) )
import Test.Hspec
import System.IO ( stdin )

spec :: Spec
spec = do
  describe "Croquis.Input.Interpreter" do
    it "should log input assignment interpretation" do
      interpretInputAssignmentL (assignInput stdin)

-- TODO - Define input control test
