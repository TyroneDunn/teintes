module Common.Except where

import Control.Monad.Trans.Except (ExceptT(..))
import Control.Monad.Trans (lift)

liftEither :: Monad m => Either e a -> ExceptT e m a
liftEither = ExceptT . return
