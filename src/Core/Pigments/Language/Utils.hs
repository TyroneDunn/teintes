module Core.Pigments.Language.Utils where

import Core.App.Lang
import Core.App.Env
import Core.Pigments.Domain
  ( Pigment
  , PigmentsStore
  , PigmentsMap
  , psGetPigments
  , psGetPigment
  , psAddPigment
  , psModifyPigment
  , psRemovePigment
  , psPigmentExists
  , pigmentNotFound
  , pigmentAlreadyExists
  )
import Common.ID (ID)

pigmentsStore :: AppM PigmentsStore
pigmentsStore = do
  Env _ _ _ pigmentsStore <- ask
  return pigmentsStore

getPigmentsFromStore :: AppM PigmentsMap
getPigmentsFromStore = do
  store <- pigmentsStore
  liftSafeIO (psGetPigments store)

getPigmentFromStore :: ID -> AppM (ID, Pigment)
getPigmentFromStore id = do
  store <- pigmentsStore
  liftSafeIO (psGetPigment store id)

addPigmentToStore :: ID -> Pigment -> AppM ()
addPigmentToStore id p = do
  store <- pigmentsStore
  liftSafeIO (psAddPigment store id p)

modifyPigmentInStore :: ID -> Pigment -> AppM ()
modifyPigmentInStore id p = do
  store <- pigmentsStore
  liftSafeIO (psModifyPigment store id p)

removePigmentFromStore :: ID -> AppM ()
removePigmentFromStore id = do
  store <- pigmentsStore
  liftSafeIO (psRemovePigment store id)

pigmentExistsInStore :: ID -> AppM Bool
pigmentExistsInStore id = do
  store <- pigmentsStore
  liftSafeIO (psPigmentExists store id)

ensurePigmentExists :: ID -> AppM ()
ensurePigmentExists id = do
  store <- pigmentsStore
  pigmentExists <- liftSafeIO (psPigmentExists store id)
  if pigmentExists
    then return ()
    else throwError (pigmentNotFound id)

ensurePigmentDoesNotExist :: ID -> AppM ()
ensurePigmentDoesNotExist id = do
  store <- pigmentsStore
  pigmentExists <- liftSafeIO (psPigmentExists store id)
  if not pigmentExists
    then return ()
    else throwError (pigmentAlreadyExists id)
