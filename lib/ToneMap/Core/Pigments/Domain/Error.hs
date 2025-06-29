module ToneMap.Core.Pigments.Domain.Error where

import Common.Result (AppError(..))
import Common.ID (ID)

pigmentNotFound :: ID -> AppError
pigmentNotFound pid = NotFound ("Pigment '" ++ pid ++ "' not found.")

pigmentAlreadyExists :: ID -> AppError
pigmentAlreadyExists pid = InvalidInput ("Pigment " ++ pid ++ " already exists.")
