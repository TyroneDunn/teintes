module Teintes.InternalDSLV2.Error
    ( formatError ) where

import Teintes.CoreV2.App ( Error(..) )


formatError :: Error -> String
formatError (DependencyError msg)       = "teintes: " ++ msg
formatError (InvalidInput msg)          = "teintes: " ++ msg
formatError (IOError msg)               = "teintes: " ++ msg
formatError (ResourceAlreadyExists msg) = "teintes: " ++ msg
formatError (ResourceNotFound msg)      = "teintes: " ++ msg
