module ToneMap.Core.Colours.Domain.Colour where

import ToneMap.Core.App.Domain ( ID )

data Colour
  = Pure ID
  | Impure ID
  deriving (Eq,Ord,Read,Show)
