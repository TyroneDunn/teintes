module Teintes.Core.Colours.Error where

import Teintes.Core.App ( Error(..), ID, getID )

colourAlreadyExists :: ID -> Error
colourAlreadyExists cid = InvalidInput ("Colour " ++ getID cid ++ " already exists")

colourNotFound :: ID -> Error
colourNotFound cid = ResourceNotFound ("Colour '" ++ getID cid ++ "' not found")
