module ToneMap.Core.App.Infrustructure.Update where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Infrustructure.EventChan ( EventChan, readChan, writeChan )
import ToneMap.Core.App.Language ( parseEventL, EffectL )
import ToneMap.Core.Output.Domain ( View(..) )
import Control.Monad.Free ( Free( Pure ) )
import Control.Monad.State ( execState )

runUpdate :: (EffectL () -> IO ()) -> Model -> EventChan -> IO ()
runUpdate interpret model eventChan = do
  event <- readChan eventChan
  let (model', effects') = parse event
  interpret effects'
  runUpdate interpret model' eventChan
    where
      parse e = execState (parseEventL e) (model, Pure ())
