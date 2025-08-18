module Teintes.Cli.Error where

import Teintes.Core.App ( Error(..) )

formatError :: Error -> String
formatError (ResourceNotFound msg) = "teintes: " ++ msg
formatError (ResourceAlreadyExists msg) = "teintes: " ++ msg
formatError (InvalidInput msg) = "teintes: " ++ msg
formatError (IOError msg) = "teintes: " ++ msg
formatError (UnhandledEvent) = "teintes: Unhandled event"
