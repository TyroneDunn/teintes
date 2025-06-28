module Core.Pigments.Language.Commands where

--this maybe shouldn't be in the core layer...
-- it feels like shell logic, ie interacting w
-- store, concerned with IO...

import Core.App.Lang (AppM)
import Core.Pigments.Domain
  ( Pigment
  , PigmentsMap
  )
import Core.Pigments.Language.Utils
import Common.ID (ID)

getPigments :: AppM PigmentsMap
getPigments = getPigmentsFromStore

getPigment :: ID -> AppM (ID,Pigment)
getPigment id = getPigmentFromStore id

addPigment :: ID -> Pigment -> AppM ()
addPigment id pigment = do
  ensurePigmentDoesNotExist id
  addPigmentToStore id pigment

modifyPigment :: ID -> Pigment -> AppM ()
modifyPigment id newPigment = do
  ensurePigmentExists id
  modifyPigmentInStore id newPigment

removePigment :: ID -> AppM ()
removePigment id = do
  ensurePigmentExists id
  removePigmentFromStore id

pigmentExists :: ID -> AppM Bool
pigmentExists id = pigmentExistsInStore id
