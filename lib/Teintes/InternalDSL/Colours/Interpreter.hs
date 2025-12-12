module Teintes.InternalDSL.Colours.Interpreter where

import Teintes.Core.App
import Teintes.Core.Colours
import Teintes.InternalDSL.Colours.Effect
import qualified Teintes.Core.Colours as Col ( Colour(Pure) )
import Teintes.InternalDSL.Utils
import Teintes.Data.File.Colours.Store
import Control.Monad.Free
import Data.Map ( toList )

interpretColoursStoreControlL :: ColoursStoreControlL a -> IO a
interpretColoursStoreControlL script
  = foldFree interpretColoursStoreControlF script

interpretColoursStoreControlF :: ColoursStoreControlF a -> IO a
interpretColoursStoreControlF (LoadColours next) = do
  cs <- fileGetColours coloursDat
  return (next cs)

interpretColoursStoreControlF (LoadColour cid next) = do
  result <- fileGetColour coloursDat cid
  case result of
    Right (_,c) -> return (next (success c))
    Left err -> return (next (failure err))

interpretColoursStoreControlF (StoreColour cid c next) = do
  result <- fileAddColour coloursDat cid c
  return (next result)

interpretColoursStoreControlF (ModifyColour cid c next) = do
  result <- fileModifyColour coloursDat cid c
  return (next result)

interpretColoursStoreControlF (RemoveColour cid next) = do
  result <- fileRemoveColour coloursDat cid
  return (next result)

interpretColoursStoreControlF (ShowColour cid c next) = do
  putStr (formatColour cid c)
  return (next ())

interpretColoursStoreControlF (ShowColours cs next) = do
  putStr (formatColours cs)
  return (next ())

interpretColoursStoreControlF (ColoursDependOnMixture mid next) = do
  ecs <- fileGetColours coloursDat
  case ecs of
    Right cs -> do
      let isDependedUpon = elem mid $ map (\(Impure id) -> id) $ filter isImpure $ map snd $ toList cs
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isImpure (Impure _) = True
    isImpure _ = False

interpretColoursStoreControlF (ColoursDependOnPigment pid next) = do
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
