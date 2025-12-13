module Teintes.Core.Colours.Colour where

import Teintes.Core.App ( ID )

data Colour
  = Pure ID
  | Impure ID
  deriving (Eq,Ord,Read,Show)
