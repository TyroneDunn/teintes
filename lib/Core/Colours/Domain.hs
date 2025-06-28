module Core.Colours.Domain
  ( Colour(..)
  , ColoursMap
  , lookupColour
  , insertColour
  , updateColour
  , deleteColour
  , ColoursStore(..)
  , GetColours
  , GetColour
  , AddColour
  , ModifyColour
  , RemoveColour
  , ColourExists
  , colourNotFound
  , colourAlreadyExists
  ) where

import Core.Colours.Domain.Colour (Colour(..))
import Core.Colours.Domain.Map
  ( ColoursMap
  , lookupColour
  , insertColour
  , updateColour
  , deleteColour
  )
import Core.Colours.Domain.Store
  ( ColoursStore(..)
  , GetColours
  , GetColour
  , AddColour
  , ModifyColour
  , RemoveColour
  , ColourExists
  )
import Core.Colours.Domain.Error
  ( colourNotFound
  , colourAlreadyExists
  )
