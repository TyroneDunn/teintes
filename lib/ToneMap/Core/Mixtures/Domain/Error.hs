module ToneMap.Core.Mixtures.Domain.Error where

import ToneMap.Core.App.Domain ( Error(..), ID, getID )

mixtureAlreadyExists :: ID -> Error
mixtureAlreadyExists id = InvalidInput ("Mixture " ++ getID id ++ " already exists.")

mixtureNotFound :: ID -> Error
mixtureNotFound id = ResourceNotFound ("Mixture '" ++ getID id ++ "' not found.")
