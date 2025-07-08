{-# LANGUAGE BlockArguments #-}
module Spec.Croquis.InterpreterSpec where

import Test.Hspec

import ToneMap.Croquis.Interpreter ( interpret
                                   )
import ToneMap.Core.App.Language.Effect.Scripts ( empty )
import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Init ( initialiseApp )
import ToneMap.Core.App.Language ( parse )

spec :: Spec
spec = do
  describe "Croquis.Interpreter" do
    it "should log script interpretation" do
      let (_, effects') = parse Model empty initialiseApp
      interpret effects'
      putStrLn "undefined test"
