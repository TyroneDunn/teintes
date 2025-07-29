{-# LANGUAGE GADTs #-}
module ToneMap.Core.Output.Language.Event where

import ToneMap.Core.Output.Domain ( View )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type OutputL = Free OutputF

data OutputF next
  = forall a. ParseOutputConfiguration (OutputConfigurationL a) (a -> next)

instance Functor OutputF where
  fmap g (ParseOutputConfiguration script next) = ParseOutputConfiguration script (g . next)

parseOutputConfiguration :: OutputConfigurationL a -> OutputL a
parseOutputConfiguration script = Free (ParseOutputConfiguration script Pure) 


type OutputConfigurationL = Free OutputConfigurationF

data OutputConfigurationF next = ConfigOutput Handle (() -> next)

instance Functor OutputConfigurationF where
  fmap g (ConfigOutput h next) = ConfigOutput h (g . next) 

configOutput :: Handle -> OutputConfigurationL ()
configOutput handle = Free (ConfigOutput handle Pure)


type OutputApiL = Free OutputApiF

data OutputApiF next
  = PutViewRequest View (() -> next)

instance Functor OutputApiF where
  fmap g (PutViewRequest view next) = PutViewRequest view (g . next)

requestPutView :: View -> OutputApiL ()
requestPutView view = Free (PutViewRequest view Pure)


-- TODO - Move to Output.Domain module
type Height = Int
type Width = Int
