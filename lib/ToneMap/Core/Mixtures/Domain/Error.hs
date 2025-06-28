module Core.Mixtures.Domain.Error where

import Common.ID (ID)
import Common.Result (AppError(..))

mixtureAlreadyExists :: ID -> AppError
mixtureAlreadyExists id = InvalidInput ("Mixture " ++ id ++ " already exists.")

mixtureNotFound :: ID -> AppError
mixtureNotFound id = NotFound ("Mixture '" ++ id ++ "' not found.")
