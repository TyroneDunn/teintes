deps := "-i./src"

rmain:
  runghc {{deps}} ./src/Main.hs $COLOURS_URL $MIXTURES_URL $PIGMENTS_URL

interpret file:
  ghci {{deps}} {{file}}

imain:
  ghci {{deps}} ./src/Main.hs

icolour:
  ghci {{deps}} ./core/Colour/Frontend/CLI.hs

imixture:
  ghci {{deps}} ./core/Mixture/Frontend/CLI.hs

ipigment:
  ghci {{deps}} ./core/Pigment/Frontend/CLI.hs

clean:
  rm *.hi *.o
 
