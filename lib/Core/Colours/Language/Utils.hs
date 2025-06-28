module Core.Colours.Language.Utils where

import Core.App.Lang
  ( AppM
  , ask
  , throwError
  , liftSafeIO
  )
import Core.App.Env (Env(..))
import Common.ID (ID)
import Common.Result (Result)
import Core.Colours.Domain
  ( Colour
  , ColoursMap
  , ColoursStore
  , csGetColours
  , csGetColour
  , csAddColour
  , csModifyColour
  , csRemoveColour
  , csColourExists
  , colourNotFound
  , colourAlreadyExists
  )
import Core.Mixtures.Language.Utils (ensureMixtureExists)
import Core.Pigments.Language.Utils (ensurePigmentExists)

coloursStore :: AppM ColoursStore
coloursStore = do
  Env _ coloursStore _ _ <- ask
  return coloursStore

getColoursFromStore :: AppM ColoursMap
getColoursFromStore = do
  store <- coloursStore
  liftSafeIO (csGetColours store)

getColourFromStore :: ID -> AppM (ID,Colour)
getColourFromStore id = do
  store <- coloursStore
  liftSafeIO (csGetColour store id)

addColourToStore :: ID -> Colour -> AppM ()
addColourToStore id colour = do
  store <- coloursStore
  liftSafeIO (csAddColour store id colour)

modifyColourInStore :: ID -> Colour -> AppM ()
modifyColourInStore id colour = do
  store <- coloursStore
  liftSafeIO (csModifyColour store id colour)

removeColourFromStore :: ID -> AppM ()
removeColourFromStore id = do
  store <- coloursStore
  liftSafeIO (csRemoveColour store id)

ensureColourExists :: ID -> AppM ()
ensureColourExists id = do
  store <- coloursStore
  colourExists <- liftSafeIO (csColourExists store id)
  if not colourExists
    then throwError (colourNotFound id)
    else return ()

ensureColourDoesNotExist :: ID -> AppM ()
ensureColourDoesNotExist id = do
  store <- coloursStore
  colourExists <- liftSafeIO (csColourExists store id)
  if colourExists
    then throwError (colourAlreadyExists id)
    else return ()
