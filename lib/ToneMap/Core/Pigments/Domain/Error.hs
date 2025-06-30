module ToneMap.Core.Pigments.Domain.Error where

import ToneMap.Core.App.Domain
  ( Error(..)
  , ID
  , getID
  )

pigmentNotFound :: ID -> Error
pigmentNotFound pid = ResourceNotFound ("Pigment '" ++ (getID pid) ++ "' not found.")

pigmentAlreadyExists :: ID -> Error
pigmentAlreadyExists pid = InvalidInput ("Pigment " ++ (getID pid) ++ " already exists.")
