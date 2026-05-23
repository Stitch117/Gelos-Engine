--Functions:
--print(string)
--CreateObject(string: filename, posX, posY, posZ)
--DeleteObject(GameObject)
--AddForce(GameObject, x, y, z)
--GetPosition(GameObject)  defines varibales ObjectPositionX, ObjectPositionY and ObjectPositionZ to the position of the gameobject
--SetPosition(GameObject, x, y, z)

--32 pixels is one tile, But AddForce(object, 1, 0, 0) will move ONE TILE to the right

--gameObject is a reference to the obejct with the script attached

local script = {}

script.Lit = false

--Start called on begin play
function script.Start(gameObject)
   RegisterScript("LC2", script) 
end


--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
 
end


--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)

   if script.Lit == true then
      SetLightColor(2, 0, 0, 1)
   else
      SetLightColor(2, 0, 0, 0)
   end
         
end

return script
