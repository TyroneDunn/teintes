module Core.Colours.Domain.Colour where

import Common.ID (ID)

data Colour
  = Pure ID
  | Impure ID
  deriving (Eq, Show, Read)
