module Teintes.Core.Colours.Domain.Colour where

import Teintes.Core.App.Domain ( ID )

data Colour
  = Pure ID
  | Impure ID
  deriving (Eq,Ord,Read,Show)
