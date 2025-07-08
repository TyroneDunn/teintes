{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.InterpreterSpec where

import ToneMap.Croquis.Interpreter ( interpret )
import ToneMap.Core.App.Language ( terminateAppRequest )
import ToneMap.Core.App.Init ( initialiseApp )
import ToneMap.Core.App.Language.Effect.Scripts ( empty )
import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Init ( initialiseApp )
import ToneMap.Core.App.Language ( parse )
import Test.Hspec

spec :: Spec
spec = do
  describe "Croquis.Interpreter" do
    it "should log simple script interpretation" do
      let (_, effects') = parse Model empty terminateAppRequest
      interpret effects'

    it "should log initialise app script interpretation" do
      let (_, effects') = parse Model empty initialiseApp
      interpret effects'
