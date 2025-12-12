module Teintes.Core.App.Result where

import Teintes.Core.App.Error

type Result a = Either Error a

failure :: Error -> Result a
failure e = Left e

success :: a -> Result a
success x = Right x
