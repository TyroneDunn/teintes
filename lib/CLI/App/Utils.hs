module CLI.App.Utils where

import Core.App.Lang
import Core.App.Env
import Common.ID (ID)
import Common.Result
import System.IO (hFlush, hPutStrLn, stderr, stdout)
import Data.Char (isDigit)

-- TODO - use block arguments

putProjectName :: AppM ()
putProjectName = do
  Env (AppMetadata n _) _ _ _ <- ask
  liftIO (putStrLn n)

putOptions :: [String] -> AppM ()
putOptions os = liftIO $ do
  sequence_ (map putStrLn os)
  hFlush stdout

putString :: String -> AppM ()
putString s = liftIO $ do
  putStr s
  hFlush stdout

putLine :: String -> AppM ()
putLine s = liftIO (putStrLn s)

putError :: String -> AppM ()
putError msg = liftIO $ do
  hPutStrLn stderr (errStr msg)
  hFlush stderr
  where
    errStr msg = "[ERROR] - " ++ msg

getString :: AppM String
getString = liftIO getLine

getOption :: AppM String
getOption = liftIO $ do
  putStr "Select an option: "
  hFlush stdout
  getLine

queryID :: AppM ID
queryID = liftSafeIO $ do
  putStr "ID: "
  hFlush stdout
  x <- getLine
  if null x
    then return (failure (InvalidInput "Null id."))
    else return (success x)

queryQuantity :: AppM Int
queryQuantity = liftSafeIO $ do
  putStr "Quantity: "
  hFlush stdout
  x <- getLine
  if null x
  then return (failure (InvalidInput "Null id."))
  else if not (all isDigit x)
  then return (failure (InvalidInput "Invalid numeric quantity value."))
  else return (success (read x))

viewData :: Show a => a -> AppM ()
viewData d = liftIO $ do
  putStr (show d)
  getLine -- todo - hide echo input
  return ()

exit :: AppM ()
exit = return ()

handleError :: AppError -> AppM ()
handleError (NotFound e)     = putError e
handleError (InvalidInput e) = putError e
handleError (IOError e)      = putError e
