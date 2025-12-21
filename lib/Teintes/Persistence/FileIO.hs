module Teintes.Persistence.FileIO where

import Teintes.CoreV2.App ( Result, failure, success, Error(..) )
import Control.Exception ( IOException, try, displayException )
import System.IO
  ( IOMode(ReadMode, WriteMode)
  , hClose
  , hGetContents'
  , hPutStrLn
  , openFile ) 

fRead :: FilePath -> IO (Result String)
fRead fp = do
  h <- openFile fp ReadMode
  r <- try (hGetContents' h) :: IO (Either IOException String)
  hClose h
  case r of
    Left  e -> return (failure (IOError (displayException e)))
    Right d -> return (success d)
        
fWrite :: FilePath -> String -> IO (Result ())
fWrite fp d = do
  h <- openFile fp WriteMode
  r <- try (hPutStrLn h d) :: IO (Either IOException ())
  hClose h
  case r of
    Left  e -> return (failure (IOError (displayException e)))
    Right _ -> return (success ())

fAppend :: FilePath -> String -> IO (Result ())
fAppend fp d = undefined  -- TODO - Define fAppend action
