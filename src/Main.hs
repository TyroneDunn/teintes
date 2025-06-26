import Core.App.Lang (AppM(..))
import Core.App.Env
import CLI.App (app)
import Data.File.Colours.Store (mkFileColoursStore)
import Data.File.Mixtures.Store (mkFileMixturesStore)
import Data.File.Pigments.Store (mkFilePigmentsStore)
import System.Environment (getArgs)
import System.IO (stderr, hPutStrLn)
import Control.Monad.Trans.Reader
import Control.Monad.Trans.Except

main :: IO ()
main = do
  args <- getArgs
  case args of
    []              -> hPutStrLn stderr "File paths required."
    paths@[x, y, z] -> runApp paths
    _               -> hPutStrLn stderr "Bad paths."

runApp :: [FilePath] -> IO ()
runApp paths = do
  eRes <- runExceptT (runReaderT (runAppM app) stubEnv)
  case eRes of
    Left  e -> putStrLn ("[FATAL] " ++ (show e))
    Right _ -> return ()
  -- where
    -- env = Env (AppMetadata "Test Project" "0.0.1") _cs _ms _ps                  

{-
stubRunApp :: IO ()
stubRunApp = do
  eRes <- runExceptT (runReaderT (runAppM cli) stubEnv)
  case eRes of
    Left  e -> putStrLn ("[FATAL] " ++ (show e))
    Right _ -> return ()
-}

stubEnv :: Env
stubEnv = Env
  (AppMetadata "Mock Env" "0.0.0")
  (mkFileColoursStore  "./data/colours.dat")
  (mkFileMixturesStore "./data/mixtures.dat")
  (mkFilePigmentsStore "./data/pigments.dat")
