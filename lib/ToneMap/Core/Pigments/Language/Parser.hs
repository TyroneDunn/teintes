module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( ID, Model )
import ToneMap.Core.App.Language.Effect
  ( EffectL
  , loadPigment
  , renderPigment
  , throwError
  , unhandledEvent
  )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreEventL(..)
  , PigmentsStoreEventF(..)
  )
import Control.Monad.Free ( Free(..) )

parse :: Model -> PigmentsStoreEventL () -> (Model, EffectL ())
parse model (Free (GetPigmentsRequested _))
  = parseGetPigmentsRequest model

parse model (Free (GetPigmentRequested pid _))
  = parseGetPigmentRequest model pid
 
{-  AddPigmentRequest    -> (model,[])
    ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}

parseGetPigmentsRequest :: Model -> (Model, EffectL ())
parseGetPigmentsRequest s = (s, unhandledEvent)

parseGetPigmentRequest :: Model -> ID -> (Model, EffectL ())
parseGetPigmentRequest s pid = (s, mkGetPigmentScript pid)

mkGetPigmentScript :: ID -> EffectL ()
mkGetPigmentScript pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> renderPigment p
