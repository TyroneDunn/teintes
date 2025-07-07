module ToneMap.Core.App.Init where

import ToneMap.Core.App.Language.Event
  ( EventL, requestNewInputSource, requestStartListening )
import System.IO ( stdin )

initialiseApp :: EventL ()
initialiseApp = do
  requestNewInputSource stdin
  requestStartListening
