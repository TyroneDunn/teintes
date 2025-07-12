module ToneMap.Core.Colours.Domain.Error where

import ToneMap.Core.App.Domain ( Error(..), ID, getID )

colourAlreadyExists :: ID -> Error
colourAlreadyExists id = InvalidInput ("Colour " ++ getID id ++ " already exists.")

colourNotFound :: ID -> Error
colourNotFound id = ResourceNotFound ("Colour '" ++ getID id ++ "' not found.")
