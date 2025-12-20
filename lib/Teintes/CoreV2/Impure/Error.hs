module Teintes.CoreV2.Impure.Error where

import Teintes.CoreV2.App ( Error(..), ID )


impureToneAlreadyExists :: ID -> Error
impureToneAlreadyExists iid
  = InvalidInput ("Impure Tone " ++ iid ++ " already exists")

impureToneNotFound :: ID -> Error
impureToneNotFound iid
  = ResourceNotFound ("Impure Tone '" ++ iid ++ "' not found")
