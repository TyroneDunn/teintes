module ToneMap.Core.Pigments.Domain.Error where

import Common.Result (AppError(..))
import Common.ID (ID)

pigmentNotFound :: ID -> AppError
pigmentNotFound id = NotFound ("Pigment '" ++ id ++ "' not found.")

pigmentAlreadyExists :: ID -> AppError
pigmentAlreadyExists id = InvalidInput ("Pigment " ++ id ++ " already exists.")
