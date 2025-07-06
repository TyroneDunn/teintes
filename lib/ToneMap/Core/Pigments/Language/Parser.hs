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

parse :: Model -> EffectL () -> PigmentsStoreEventL () -> (Model, EffectL ())
parse model effects (Free (GetPigmentsRequested _))
  = let (model', effects') = parseGetPigmentsRequest model
    in  (model', effects >> effects')

parse model effects (Free (GetPigmentRequested pid _))
  = let (model', effects') = parseGetPigmentRequest model pid
    in  (model', effects >> effects')
 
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
