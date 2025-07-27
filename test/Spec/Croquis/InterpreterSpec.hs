{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.InterpreterSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Core.App ( parseEventL )
import ToneMap.Core.App ( configureStdCli, requestTerminateApp )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free( Pure ) )
import Control.Monad.State ( execState )
import Test.Hspec ( Spec, describe, it )

spec :: Spec
spec = do
  describe "interpretEffectL" do
    it "should log simple script interpretation" do
      let (_, effects) = execState (parseEventL requestTerminateApp) (Model, Pure ())
      interpretEffectL effects

    it "should log configure standard cli script interpretation" do
      let (_, effects) = execState (parseEventL configureStdCli) (Model, Pure ())
      interpretEffectL effects
