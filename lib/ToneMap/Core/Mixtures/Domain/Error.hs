module ToneMap.Core.Mixtures.Domain.Error where

import ToneMap.Core.App.Domain ( Error(..), ID, getID )

mixtureAlreadyExists :: ID -> Error
mixtureAlreadyExists mid = InvalidInput ("Mixture " ++ getID mid ++ " already exists.")

mixtureNotFound :: ID -> Error
mixtureNotFound mid = ResourceNotFound ("Mixture '" ++ getID mid ++ "' not found.")
