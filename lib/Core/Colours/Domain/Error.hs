module Core.Colours.Domain.Error where

import Common.ID (ID)
import Common.Result (AppError(..))

colourAlreadyExists :: ID -> AppError
colourAlreadyExists id = InvalidInput ("Colour " ++ id ++ " already exists.")

colourNotFound :: ID -> AppError
colourNotFound id = NotFound ("Colour '" ++ id ++ "' not found.")
