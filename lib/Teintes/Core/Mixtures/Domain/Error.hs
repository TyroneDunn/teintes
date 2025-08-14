module Teintes.Core.Mixtures.Domain.Error where

import Teintes.Core.App.Domain ( Error(..), ID, getID )

mixtureAlreadyExists :: ID -> Error
mixtureAlreadyExists mid = InvalidInput ("Mixture " ++ getID mid ++ " already exists.")

mixtureNotFound :: ID -> Error
mixtureNotFound mid = ResourceNotFound ("Mixture '" ++ getID mid ++ "' not found.")
