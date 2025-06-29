module ToneMap.Core.Pigments.Domain.Error where

import Common.Result (AppError(..))
import Common.ID (ID, getID)

pigmentNotFound :: ID -> AppError
pigmentNotFound pid = NotFound ("Pigment '" ++ (getID pid) ++ "' not found.")

pigmentAlreadyExists :: ID -> AppError
pigmentAlreadyExists pid = InvalidInput ("Pigment " ++ (getID pid) ++ " already exists.")
