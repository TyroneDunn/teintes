module Teintes.Cli.Commands.Init ( initialiseRepository ) where

import Teintes.Core.App ( Error(InvalidInput) )
import Teintes.Cli.Error
import Teintes.Cli.Utils ( teintesDir, dataDir, repositoryExists )
import Data.Map ( Map )
import qualified Data.Map as M ( empty ) 
import System.Directory ( createDirectory )
import System.IO ( writeFile )

initialiseRepository :: IO ()
initialiseRepository = do
  exists <- repositoryExists
  if not exists
    then createTeintesRepository
    else showRepositoryAlreadyExistsError

createTeintesRepository :: IO ()
createTeintesRepository = do
  createDirectory teintesDir
  createDirectory dataDir
  writeFile (dataDir ++ "colours.dat")  e
  writeFile (dataDir ++ "mixtures.dat") e
  writeFile (dataDir ++ "pigments.dat") e
  putStrLn "[INFO] - Teintes repository initialised"
    where
      e = show (M.empty :: Map Int Int)

showRepositoryAlreadyExistsError :: IO ()
showRepositoryAlreadyExistsError = putStrLn (formatError (InvalidInput "Repository already exists"))
