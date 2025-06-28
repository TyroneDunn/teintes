module ToneMap.Core.App.Effects.UnhandledEvent where

import ToneMap.Core.App.Effect
import ToneMap.Core.App.Event (Event)
import Common.Payload (mkPayload)

unhandledEvent :: Event -> Effect
unhandledEvent event = Effect id payload
  where
    id      = Identifier "[App] Unhandled Event Error"
    payload = mkPayload [("event", show event)]
