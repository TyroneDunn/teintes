module Teintes.Core.App.Domain.Result where

import Teintes.Core.App.Domain.Error

type Result a = Either Error a

failure :: Error -> Result a
failure e = Left e

success :: a -> Result a
success x = Right x
