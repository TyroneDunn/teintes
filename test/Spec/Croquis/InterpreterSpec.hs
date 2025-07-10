{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.InterpreterSpec where

import ToneMap.Croquis.Interpreter ( interpret )
import ToneMap.Core.App.Language ( requestTerminateApp )
import ToneMap.Core.App.Init ( initialiseApp )
import ToneMap.Core.App.Language.Effect.Scripts ( empty )
import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Init ( initialiseApp )
import ToneMap.Core.App.Language ( parseEventL )
import Test.Hspec
import Control.Monad.State ( execState )

spec :: Spec
spec = do
  describe "Croquis/Interpreter" do
    it "should log simple script interpretation" do
      let (_, effects') = execState (parseEventL requestTerminateApp) (Model, empty)
      interpret effects'

    it "should log initialise app script interpretation" do
      let (_, effects') = execState (parseEventL initialiseApp) (Model, empty)
      interpret effects'
