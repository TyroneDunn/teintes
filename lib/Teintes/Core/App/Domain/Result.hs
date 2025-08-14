module Teintes.Core.App.Domain.Result
  ( Result
  , success
  , failure
  ) where

import Teintes.Core.App.Domain.Error ( Error )

-- TODO - Redefine using as unique data type, not type alias
--        Refer to Validation type definition
type Result a = Either Error a

failure :: Error -> Result a
failure e = Left e

success :: a -> Result a
success x = Right x
