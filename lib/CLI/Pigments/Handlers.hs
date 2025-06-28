module CLI.Pigments.Handlers where

import CLI.App.Utils
  ( putLine
  , viewData
  , queryID
  )
import CLI.Pigments.Utils (queryPigmentDefinition)
import Core.App.Lang (AppM)
import qualified Core.Pigments.Language.Commands as Cmd
import Core.Pigments.Language.Utils
  ( ensurePigmentExists
  , ensurePigmentDoesNotExist
  )

viewPigments :: AppM ()
viewPigments = do
  pigments <- Cmd.getPigments
  putLine "All Pigments:"
  viewData pigments

viewPigment :: AppM ()
viewPigment = do
  putLine "Display Pigment"
  id <- queryID
  pigmentRecord <- Cmd.getPigment id
  viewData pigmentRecord
  
addPigment :: AppM ()
addPigment = do
  putLine "New Pigment"
  id <- queryID
  ensurePigmentDoesNotExist id
  pigment <- queryPigmentDefinition
  Cmd.addPigment id pigment
  putLine ("Pigment '" ++ id ++ "' added.")
  
modifyPigment = do
  putLine "Modify Pigment"
  id <- queryID
  ensurePigmentExists id
  pigment <- queryPigmentDefinition
  Cmd.modifyPigment id pigment
  putLine ("Pigment '" ++ id ++ "' modified.")
  
removePigment = do
  putLine "Remove Pigment"
  id <- queryID
  ensurePigmentExists id
  Cmd.removePigment id
  putLine ("Pigment " ++ id ++ " removed.")
