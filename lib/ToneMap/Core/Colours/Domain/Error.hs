module ToneMap.Core.Colours.Domain.Error where

import ToneMap.Core.App.Domain ( Error(..), ID, getID )

colourAlreadyExists :: ID -> Error
colourAlreadyExists cid = InvalidInput ("Colour " ++ getID cid ++ " already exists.")

colourNotFound :: ID -> Error
colourNotFound cid = ResourceNotFound ("Colour '" ++ getID cid ++ "' not found.")
