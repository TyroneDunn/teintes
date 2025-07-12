{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.InterpreterSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Language ( parseEventL )
import ToneMap.Core.App.Language.Event.Scripts ( provideStdInitSequence, requestTerminateApp )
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

    it "should log provide init sequence script interpretation" do
      let (_, effects) = execState (parseEventL provideStdInitSequence) (Model, Pure ())
      interpretEffectL effects
