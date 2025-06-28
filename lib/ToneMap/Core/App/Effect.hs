module ToneMap.Core.App.Effect where

import Common.Payload

data Effect = Effect Identifier Payload

data Identifier = Identifier String
  deriving (Eq,Read,Show)
