module ToneMap.Core.App.Effect where

import Common.Payload

data Effect = Effect Identifier Payload
  deriving (Eq,Read,Show)

data Identifier = Identifier String
  deriving (Eq,Read,Show)
