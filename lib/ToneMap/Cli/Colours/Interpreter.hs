module ToneMap.Cli.Colours.Interpreter where

import ToneMap.Core.App
import ToneMap.Core.Colours
import qualified ToneMap.Core.Colours as Col ( Colour(Pure) )
import ToneMap.Cli.Runtime
import ToneMap.Cli.Utils
import ToneMap.Data.File.Colours.Store
import Control.Monad.Free
import Data.Either.Validation
import Data.Map ( toList )

interpretColoursStoreControlL :: Runtime -> ColoursStoreControlL a -> IO a
interpretColoursStoreControlL runtime script
  = foldFree (interpretColoursStoreControlF runtime) script

interpretColoursStoreControlF :: Runtime -> ColoursStoreControlF a -> IO a
interpretColoursStoreControlF _runtime (LoadColours next) = do
  cs <- fileGetColours coloursDat
  return (next cs)

interpretColoursStoreControlF _runtime (LoadColour cid next) = do
  result <- fileGetColour coloursDat cid
  case result of
    Right (_,c) -> return (next (success c))
    Left err -> return (next (failure err))

interpretColoursStoreControlF _runtime (StoreColour cid c next) = do
  result <- fileAddColour coloursDat cid c
  return (next result)

interpretColoursStoreControlF _runtime (ModifyColour cid c next) = do
  result <- fileModifyColour coloursDat cid c
  return (next result)

interpretColoursStoreControlF _runtime (RemoveColour cid next) = do
  result <- fileRemoveColour coloursDat cid
  return (next result)

interpretColoursStoreControlF _runtime (ShowColour cid c next) = do
  putStr (formatColour cid c)
  return (next ())

interpretColoursStoreControlF _runtime (ShowColours cs next) = do
  putStr (formatColours cs)
  return (next ())

interpretColoursStoreControlF _runtime (ColoursDependOnMixture mid next) = do
  ecs <- fileGetColours coloursDat
  case ecs of
    Right cs -> do
      let isDependedUpon = elem mid $ map (\(Impure id) -> id) $ filter isImpure $ map snd $ toList cs
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isImpure (Impure _) = True
    isImpure _ = False

interpretColoursStoreControlF _runtime (ColoursDependOnPigment pid next) = do
  ecs <- fileGetColours coloursDat
  case ecs of
    Right cs -> do
      let isDependedUpon = elem pid $ map (\(Col.Pure id) -> id) $ filter isPure $ map snd $ toList cs
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isPure (Col.Pure _) = True
    isPure _ = False

formatColours :: ColoursMap -> String
formatColours cs = foldl (<>) "" $ map (\(cid,c) -> formatColour cid c) $ toList cs

formatColour :: ID -> Colour -> String
formatColour cid (Col.Pure pcid) =
     "Colour '" ++ getID cid ++ "'\n"
  ++ "  Pure: '" ++ getID pcid ++ "'\n"
formatColour cid (Impure icid) =
     "Colour '" ++ getID cid ++ "'\n"
  ++ "  Impure: '" ++ getID icid ++ "'\n"
