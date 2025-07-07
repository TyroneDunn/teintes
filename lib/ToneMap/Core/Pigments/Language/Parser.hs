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
parse model effects (Free (LoadPigmentsRequest _))
  = let (model', effects') = parseLoadPigmentsRequest model
    in  (model', effects >> effects')

parse model effects (Free (LoadPigmentRequest pid _))
  = let (model', effects') = parseLoadPigmentRequest model pid
    in  (model', effects >> effects')
 
{-  AddPigmentRequest    -> (model,[])
    ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}

parseLoadPigmentsRequest :: Model -> (Model, EffectL ())
parseLoadPigmentsRequest s = (s, unhandledEvent)

parseLoadPigmentRequest :: Model -> ID -> (Model, EffectL ())
parseLoadPigmentRequest s pid = (s, mkLoadPigmentScript pid)

mkLoadPigmentScript :: ID -> EffectL ()
mkLoadPigmentScript pid = do
  ep <- loadPigment pid
  case ep of
    Left  err -> throwError err
    Right p   -> renderPigment p
