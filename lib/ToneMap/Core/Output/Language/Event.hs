module ToneMap.Core.Output.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type OutputConfigurationL = Free OutputConfigurationF

data OutputConfigurationF next = ConfigureOutput Handle (() -> next)

instance Functor OutputConfigurationF where
  fmap g (ConfigureOutput h next) = ConfigureOutput h (g . next) 

configureOutput :: Handle -> Width -> Height -> OutputConfigurationL ()
configureOutput handle _w _h = Free (ConfigureOutput handle Pure)

-- TODO - Move to Output.Domain module
type Height = Int
type Width = Int
