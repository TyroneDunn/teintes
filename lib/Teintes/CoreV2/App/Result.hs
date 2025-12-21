module Teintes.CoreV2.App.Result where

import Teintes.CoreV2.App.Error

type Result a = Either Error a

failure :: Error -> Result a
failure e = Left e

success :: a -> Result a
success x = Right x
