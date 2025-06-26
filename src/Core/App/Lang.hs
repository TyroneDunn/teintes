module Core.App.Lang
  ( AppM(..)
  , module Control.Monad.Reader.Class
  , module Control.Monad.IO.Class
  , module Control.Monad.Error.Class
  , liftSafeIO
  ) where

-- TODO - replace deprecated error with except

import Core.App.Env
import Common.Result (AppError(..), Result)
import Control.Monad.Trans.Reader (ReaderT(..))
import Control.Monad.Trans.Except
import Control.Monad.Trans.Class
import Control.Monad.Reader.Class
import Control.Monad.IO.Class (MonadIO, liftIO)
import Control.Monad.Error.Class

newtype AppM a = AppM { runAppM :: ReaderT Env (ExceptT AppError IO) a }
  deriving (Functor, Applicative, Monad, MonadIO, MonadReader Env)

instance MonadError AppError AppM where
  throwError e = AppM $ lift $ throwError e
  catchError (AppM action) handler = AppM $ ReaderT $ \env ->
    catchError (runReaderT action env) (\e -> runReaderT (runAppM (handler e)) env)

-- todo - move lang and new utils file to App.Language
--      - move liftSafeIO to Utils
--      - create App.Language module interface
liftSafeIO :: IO (Result a) -> AppM a
liftSafeIO f = AppM $ lift $ ExceptT f
