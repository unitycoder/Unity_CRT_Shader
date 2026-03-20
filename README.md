# Unity_CRT_Shader
CRT shader effect for full screen Post Processing or Regular objects.
This sample repo uses BIRP (builtin render pipeline)

### Original Source
- https://www.shadertoy.com/view/XsjSzR (Public Domain by Timothy Lottes)

### Usage : Post Processing
- Add CRT Post Processing effect to PostProcessing Volume
<img width="804" height="474" alt="image" src="https://github.com/user-attachments/assets/aff590d8-b3fb-48af-b293-17ca3a287860" />


### Usage : Regular Object Shader
- Assign Materials/CRT (Object) to your object
- Have some texture in the object (otherwise doesnt look good)
- Tip: You could have rendertexture in the object to render camera view with this effect (on tv screen etc)
<img width="896" height="485" alt="image" src="https://github.com/user-attachments/assets/69031ed7-72b4-40b6-8b57-fc09423a435d" />
