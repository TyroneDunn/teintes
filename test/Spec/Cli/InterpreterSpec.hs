{-# LANGUAGE BlockArguments #-}
module Spec.Cli.InterpreterSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Core.App ( parseEventL )
import ToneMap.Core.App ( provideStdInitSequence, requestTerminateApp )
import ToneMap.Cli.Runtime ( newRuntime )
import ToneMap.Cli.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free( Pure ) )
import Control.Monad.State ( execState )
import Test.Hspec ( Spec, describe, it )

spec :: Spec
spec = do
  describe "Cli.Interpreter" do
    it "should interpret simple script" do
      let (_model, effects) = execState (parseEventL requestTerminateApp) (Model, Pure ())
      runtime <- newRuntime
      interpretEffectL runtime effects
      return ()

    it "should interpret provide std init sequence script" do
      let (_model, effects) = execState (parseEventL provideStdInitSequence) (Model, Pure ())
      runtime <- newRuntime
      interpretEffectL runtime effects
