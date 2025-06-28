module ToneMap.Core.App.Effect where

import Common.Payload

data Effect = Effect Identifier Payload
  deriving (Eq,Read,Show)

data Identifier = Identifier String
  deriving (Eq,Read,Show)

mkEffect :: String -> Payload -> Effect
mkEffect id pd = Effect (Identifier id) pd 
