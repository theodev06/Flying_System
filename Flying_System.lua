----Code Made By Anaël alias @yem_pa (discord) / @theodev6  (roblox)

local plr = game.Players.LocalPlayer
local char = script.Parent
local hum:Humanoid = char:WaitForChild("Humanoid")
local hrp:BasePart = char:WaitForChild("HumanoidRootPart")
local animator:Animator = hum:WaitForChild("Animator")

local uis = game:GetService("UserInputService")
local cp = game:GetService("ContentProvider")
local cts = game:GetService("ContextActionService")

local cam =  workspace.CurrentCamera

--modules
local skillsmod = require(game.ReplicatedStorage.mods.BaseSkills) --handles activation and deactivation of skills
local fxmod = require(game.ReplicatedStorage.mods.FX) -- Handles visual effects

--events
local ClientFXev = game.ReplicatedStorage.evs.ClientFX
local Spawnev = game.ReplicatedStorage.evs.Spawn


ClientFXev.OnClientEvent:Connect(function(TargetChar:Model,effect:string,bool:boolean)
	--functions used to render other players's Visual & sound Effects
	--according their actions
	if TargetChar == char then
		return
	else
		if effect == "TakeOff" then
			fxmod.TakeOff(TargetChar)
		elseif effect == "Boost" then
			fxmod.Boost(TargetChar)
		elseif effect == "AerialMovement" then
			fxmod.AerialMovement(TargetChar,bool)
		elseif effect == "GroundSlide" then
			fxmod.GroundSlide(TargetChar,bool)
		elseif effect == "BoostFlight" then
			fxmod.BoostFlight(TargetChar,bool)
		end
	end
end)

--Preloading Animations
local AnimationsFolder = game.ReplicatedStorage.animations 

local animationsToPreload = {}
for _, folder in pairs(AnimationsFolder:GetChildren()) do
	for i,v in folder:GetChildren() do
		if v:IsA("Animation") then
			table.insert(animationsToPreload, v)
		end
	end
end

cp:PreloadAsync(animationsToPreload)

--Waiting for character to be ready
--When the player joins, his character is loaded with 2 VectorForces and an AlignOrientation instance. Done server-side.

repeat task.wait() until plr.Character:GetAttribute("StunnTime") ~= nil and plr:HasAppearanceLoaded() == true

--Disabling humanoidState FallingDown
--disabling unecessary sounds
hrp:WaitForChild("Swimming"):Destroy()
hrp:WaitForChild("Splash"):Destroy()

--important Instances
local char = plr.Character
local hum = char:FindFirstChildOfClass("Humanoid")

--All used animations instances
local FLY_backwardtiltRight = game.ReplicatedStorage.animations.movements.FLY_backwardtiltRight
local FLY_backwardtiltLeft = game.ReplicatedStorage.animations.movements.FLY_backwardtiltLeft
local FLY_backwardtilt = game.ReplicatedStorage.animations.movements.FLY_backwardtilt
local FLY_forwardtilt = game.ReplicatedStorage.animations.movements.FLY_forwardtilt
local FLY_forwardtiltRight = game.ReplicatedStorage.animations.movements.FLY_forwardtiltRight
local FLY_forwardtiltLeft = game.ReplicatedStorage.animations.movements.FLY_forwardtiltLeft
local FLY_2handsboost = game.ReplicatedStorage.animations.movements.FLY_2handsboost

local Omniidlefly = game.ReplicatedStorage.animations.idle.Omniidlefly
local markidlefly = game.ReplicatedStorage.animations.idle.markidlefly
local oliveridlefly = game.ReplicatedStorage.animations.idle.oliveridlefly

local FLY_airjumpboost = game.ReplicatedStorage.animations.action.FLY_airjumpboost
local offboost = game.ReplicatedStorage.animations.action.offboost
local offboostland = game.ReplicatedStorage.animations.action.offboostland
local offboostloop = game.ReplicatedStorage.animations.action.offboostloop


local FlyAnimationIdList = {
	[tostring(FLY_backwardtiltRight.AnimationId)] = true,
	[tostring(FLY_backwardtiltLeft.AnimationId)] = true,
	[tostring(FLY_backwardtilt.AnimationId)] = true,
	[tostring(FLY_forwardtilt.AnimationId)] = true,
	[tostring(FLY_forwardtiltRight.AnimationId)] = true,
	[tostring(FLY_forwardtiltLeft.AnimationId)] = true
}
--usefull functions for stoping flying animations
local  function stopanimfunc(animator:Animator,anim:AnimationTrack)
	--Goal: Stop all the playing flying animations except the one given in parameter
	for i,v:AnimationTrack in pairs(animator:GetPlayingAnimationTracks()) do
		--We iterate through the playing animation tracks
		if v.Animation.AnimationId ~= anim.Animation.AnimationId then
			--We ensure that the animation is not the one given in parameter
			if FlyAnimationIdList[tostring(v.Animation.AnimationId)] ~= nil then
				--We filter flying animations
				if v.IsPlaying == true then
					--we Smoothly Stop each animation
					v:Stop(0.2) 
				end
			end 
		end
	end
end

local  function stopallmovement(animator:Animator)
	--Goal: Stop all the playing flying animations 
	for i,v:AnimationTrack in pairs(animator:GetPlayingAnimationTracks()) do
		--We iterate through the playing animation tracks
		if FlyAnimationIdList[tostring(v.Animation.AnimationId)] ~= nil then
			--We filter flying animations
			if v.IsPlaying == true then
				--we Smoothly Stop each animation
				v:Stop(0.5)
			end
		end 
	end
end

--Handling player death
hum.Died:Connect(function()
	--asking the server to respawn the player's character upon death
	char:SetAttribute("StunnTime",script:GetAttribute("RespawnTime") + 1)
	task.wait(script:GetAttribute("RespawnTime"))
	Spawnev:FireServer()

end)

--Handling player actions using ContextActionService

local jumpaction = "SuperJump"
local canSuperJump = true

local function SuperJumpFunc(actionName:string,inputstate:Enum.UserInputState,inputobj:InputObject)
	if inputstate ~= Enum.UserInputState.Begin  then
		--Player will "SuperJump" only when pressing an input.
		return Enum.ContextActionResult.Pass
	end
	if actionName == jumpaction and canSuperJump then
		canSuperJump = false
		task.delay(0.7,function()
			canSuperJump = true
		end)
		hrp.AssemblyLinearVelocity = Vector3.new() --nullifying player's velocity
		local Force = Vector3.new(0,1,0) --Upward force
		Force *= (hrp.AssemblyMass * workspace.Gravity) -- force norm set to weight force to counter gravity
		Force += Vector3.new(0,100,0) -- force set to 100 to make the player go up
		hrp:ApplyImpulse(Force)
	end 
	return Enum.ContextActionResult.Pass --returned Pass for future input bindings
end

--Flying action 

local fly_action = "Flyaction"
local flypowerdrag = script:GetAttribute("flypowerdrag") 
local FlyingConnection :RBXScriptConnection -- Connection to be set to the flying movement loop
local yflyaxis = 0 -- sets the fly orientation on Y-axis
--yflyaxis is set to 1 when the player wants to fly up, -1 to flying down, 0 otherwise. 

local function FlyingFunc(actionName:string,inputstate:Enum.UserInputState,inputobj:InputObject)
--Goal: Handling air movement	
	if inputstate ~= Enum.UserInputState.Begin  then
		--Action will be performed only when pressing an input.
		return Enum.ContextActionResult.Pass
	end
	
	local VectorForce:VectorForce = hrp.VectorForce --Air movement force
	local AlignOrientation:AlignOrientation = hrp.AlignOrientation --Air rotation force

	--Used animation tracks
	local backwardtiltRight_anim = animator:LoadAnimation(FLY_backwardtiltRight)
	local backwardtiltLeft_anim = animator:LoadAnimation(FLY_backwardtiltLeft)
	local backwardtilt_anim = animator:LoadAnimation(FLY_backwardtilt)
	local forwardtilt_anim = animator:LoadAnimation(FLY_forwardtilt)
	local forwardtiltRight_anim = animator:LoadAnimation(FLY_forwardtiltRight)
	local forwardtiltLeft_anim = animator:LoadAnimation(FLY_forwardtiltLeft)
	local Omniidleflyanim = animator:LoadAnimation(Omniidlefly)
	local markidleflyanim = animator:LoadAnimation(markidlefly)
	local oliveridleflyanim = animator:LoadAnimation(oliveridlefly)

	local FLY_2handsboost_anim = animator:LoadAnimation(FLY_2handsboost)

	local offboost_anim = animator:LoadAnimation(offboost)
	local offboostland_anim = animator:LoadAnimation(offboostland)
	local offboostloop_anim = animator:LoadAnimation(offboostloop)

	local idleanim = Omniidleflyanim

	if plr.Character:GetAttribute("StunnTime") <= 0  and 	plr.Character:GetAttribute("UsingSkill") == false then
		--Checking if the player is currently stunned or uses other skills
		
		if plr.Character:GetAttribute("Flying") == false then
			--checking if player is not flying
			--Goal: Start flying
			idleanim:Play() -- Playing idle animation. it has lower priority than Flying animations
			skillsmod.EnableFly(plr.Character,true) --Function sets the player's character flying attribute to true
			--function also enables player's VectorForce and AlignOrientation instances, and applies VFX/SFXs.
			
			hum:ChangeState(Enum.HumanoidStateType.Physics) --We enable full control over player's character movement.
			hum.AutoRotate = false --We enable full control over player's character rotational movement.
			
			--Player's character is thus ready to fly.
			FlyingConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
				--The flying system is now active.
				
				--Goal: make the player fly smoothly in the desired direction.
				local movefadetime = script:GetAttribute("movefadetime") --Time to fade player's chracter animation from one movement to another.
				local movestoptime = script:GetAttribute("movestoptime") --Time to smoothly stop the player's character movement.

				local drag = script:GetAttribute("flydrag")
				local force = script:GetAttribute("flyforce") --Force magnitude to propel player's character .
				local humdir = hum.MoveDirection -- player's intended movement direction
				if humdir ~= Vector3.new() then
					humdir = humdir.Unit --humdir set to Unit vector of player's intended movement direction
				end
				if plr.Character:GetAttribute("Boosting") == true then
					force = 2000 --boosting Force magnitude
					humdir = cam.CFrame.LookVector.Unit

				end
				AlignOrientation.CFrame = workspace.CurrentCamera.CFrame --Player's character rotation follows camera's orientation
				VectorForce.Force = Vector3.new(0,workspace.Gravity * hrp.AssemblyMass,0) --Force to counteract gravity
				local movevect  = Vector3.new(humdir.X,yflyaxis,humdir.Z) --Vector to apply to player's intended character movement
				local LookVector_0y = Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)--retrieving camera's LookVector on Y axis = 0
				LookVector_0y = LookVector_0y.Unit 
				
				local range = 0.4 
				--Range characterizes the necessary dot product value between player's intended 
				--movement direction and camera's LookVector.
				--range is basicaly the threshold that determines if player moves sideways or not.
				
				--Handling direction relative animations.
				if LookVector_0y:Dot(humdir) == 0 and LookVector_0y:Cross(humdir) == Vector3.new() then
					--player is not moving
					stopallmovement(animator)
				elseif LookVector_0y:Dot(humdir) < -0.1  then
					--player is moving backwards
					if LookVector_0y:Dot(humdir) >= -1.1 and LookVector_0y:Dot(humdir) <  -0.9 then
						--backwardtilt

						if backwardtilt_anim.IsPlaying == false then
							backwardtilt_anim:Play(movefadetime)
							stopanimfunc(animator,backwardtilt_anim)
						end

					elseif LookVector_0y:Cross(humdir).Y > 0 then
						--lefttilt
						if backwardtiltLeft_anim.IsPlaying == false then
							backwardtiltLeft_anim:Play(movefadetime)
							stopanimfunc(animator,backwardtiltLeft_anim)
						end
					elseif LookVector_0y:Cross(humdir).Y < 0 then
						--righttilt
						if backwardtiltRight_anim.IsPlaying == false then
							backwardtiltRight_anim:Play(movefadetime)
							stopanimfunc(animator,backwardtiltRight_anim)
						end
					end
				elseif LookVector_0y:Dot(humdir) > 0.1 then
					--player is moving forwards
					if LookVector_0y:Dot(humdir) <= 1.1 and LookVector_0y:Dot(humdir) >  0.9  then
						--forwardtilt
						if forwardtilt_anim.IsPlaying == false then
							forwardtilt_anim:Play(movefadetime)
							stopanimfunc(animator,forwardtilt_anim)
						end
					elseif LookVector_0y:Cross(humdir).Y > 0 then
						--lefttilt
						if forwardtiltLeft_anim.IsPlaying == false then
							forwardtiltLeft_anim:Play(movefadetime)
							stopanimfunc(animator,forwardtiltLeft_anim)
						end
					elseif LookVector_0y:Cross(humdir).Y < 0 then
						--righttilt
						if forwardtiltRight_anim.IsPlaying == false then
							forwardtiltRight_anim:Play(movefadetime)
							stopanimfunc(animator,forwardtiltRight_anim)
						end
					end
				elseif LookVector_0y:Dot(humdir) <= 0.1 and LookVector_0y:Dot(humdir) >= -0.1 then
					--player is moving sideways
					if LookVector_0y:Cross(humdir).Y > 0 then
						--lefttilt
						if forwardtiltLeft_anim.IsPlaying == false then
							forwardtiltLeft_anim:Play(movefadetime)
							stopanimfunc(animator,forwardtiltLeft_anim)
						end
					elseif LookVector_0y:Cross(humdir).Y < 0 then
						--righttilt
						if forwardtiltRight_anim.IsPlaying == false then
							forwardtiltRight_anim:Play(movefadetime)
							stopanimfunc(animator,forwardtiltRight_anim)
						end
					end

				end	
				--face camera movement mode
				if script:GetAttribute("CameraFlight") == true then
					--Cheking for the camera relative movement mode
					--Goal: Make the player move in the direction he is facing on the camera
					movevect  = Vector3.new(humdir.X,0,humdir.Z)

					if humdir ~= Vector3.new(0,0,0) then
						--checking if player wants to move
						movevect = movevect.Unit
						
						local Lv = cam.CFrame.LookVector --retrieving player's new moving direction

						if LookVector_0y ~= Vector3.new() then
							LookVector_0y = LookVector_0y.Unit --we normalize it to modify it's magnitude as we want
							
						end

						if LookVector_0y:Dot(movevect) < -range then
							--This means the player wants to move in the opposite direction of what he is facing on the camera
							Lv = -Lv
						elseif LookVector_0y:Dot(movevect) < range and LookVector_0y:Dot(movevect) > -range  then
							--This means the player wants to move sideways to what he is facing on the camera
							--We don't need a Y component for its movement.
							Lv = Vector3.new()
						end

						movevect = Vector3.new(humdir.X,Lv.Y,humdir.Z)
						
					end

				end

				if humdir ~= Vector3.new(0,0,0) then
					movevect = movevect.Unit--Normalizing to facilitate application of the force and drag
				end
				movevect = Vector3.new(movevect.X,movevect.Y +  yflyaxis,movevect.Z) 
				
				VectorForce.Force += movevect * hrp.AssemblyMass * force --We apply the target force 

				if hrp.AssemblyLinearVelocity.Magnitude > 0 then
					--We check if players is moving his humanoid
					--Goal: Applying Air drag to humanoid movement
					local dragvect = -hrp.AssemblyLinearVelocity.Unit --drag vector is the unit opposite of the velocity vector
					local v2 = hrp.AssemblyLinearVelocity.Magnitude ^flypowerdrag --v2 is the magnitude of the velocity vector to the power of 2 or whatever power you want. bigger v2 means stronger drag.
					VectorForce.Force += dragvect * drag * hrp.AssemblyMass * v2
					--drag is applied to initial movement force, based on the simplified drag equation.

				end
			end)
		elseif plr.Character:GetAttribute("Flying") == true then
			--checking if player is flying when input is pressed
			--Goal: disabling flying action
			stopallmovement(animator) --we stop all flying animations
			for i,v:AnimationTrack in pairs(animator:GetPlayingAnimationTracks()) do
				if v.Animation.AnimationId == idleanim.Animation.AnimationId or v.Animation.AnimationId == char.Animate.walk.WalkAnim.AnimationId then
					--we stop all idle animations and walking animations potentially active since humanoid could be running.
					v:Stop()
				end
			end

			hum:ChangeState(Enum.HumanoidStateType.Swimming) 
			--we change the humanoid state to swimming to disable re-enable humanoid movements.
			--Switched to swimming, since humanoid won't ever swim, by choice. 
			hum.AutoRotate = true --re-enable auto rotation of player's character
			yflyaxis = 0 --we reset the fly y-axis since the player isn't flying anymore.

			skillsmod.EnableFly(plr.Character,false) 
			--we set the flying attribute to false and disable 
			--the Alignorientation and AlignPosition and VectorForce instances.
			
			if FlyingConnection ~= nil then
				FlyingConnection:Disconnect() 
				--disabling the flying system by disconnecting the connection from the event.
				FlyingConnection = nil
			end
			
		end
	end
	return Enum.ContextActionResult.Pass --returned Pass for future input bindings

end
Downfly = "DownFly"
local function DownFlyFunc(actionName:string,inputstate:Enum.UserInputState,inputobj:InputObject)
	--Goal: tell the flying system, if running, that the player wants to fly down
	if plr.Character:GetAttribute("Flying") == true and plr.Character:GetAttribute("UsingSkill") == false and plr.Character:GetAttribute("StunnTime") <= 0 then
		if inputstate == Enum.UserInputState.Begin  then
			yflyaxis = -1
		elseif yflyaxis ~= 1 then
			--in case player releases the "DownFly" input while holding 
			--the "UpFly" input, we reset the yflyaxis to 0.
			yflyaxis = 0
		end
	end
	return Enum.ContextActionResult.Pass --returned Pass for future input bindings
end
UpFly = "UpFly"
local function UpFlyFunc(actionName:string,inputstate:Enum.UserInputState,inputobj:InputObject)
	--Goal: tell the flying system, if running, that the player wants to fly down
	if plr.Character:GetAttribute("Flying") == true  and plr.Character:GetAttribute("UsingSkill") == false and plr.Character:GetAttribute("StunnTime") <= 0 then
		if inputstate == Enum.UserInputState.Begin  then
			yflyaxis = 1
		elseif yflyaxis ~= -1 then
			--in case player releases the "UpFly" input 
			--while holding the "DownFly" input, we reset the yflyaxis to 0.
			yflyaxis = 0
		end
	end
	return Enum.ContextActionResult.Pass --returned Pass for future input bindings

end
--Handling boosting 
FlightBoost = "FlightBoost"
local boostcooldown = 0.5
canboost = true

local function FlightBoostFunc(actionName:string,inputstate:Enum.UserInputState,inputobj:InputObject)
	--Goal: tell the flying system, if running, that the player wants to boost
	if inputstate == Enum.UserInputState.Begin  then
		if canboost == true and plr.Character:GetAttribute("Boosting") == false 
			and plr.Character:GetAttribute("Flying") == true and plr.Character:GetAttribute("StunnTime") <= 0 
			and plr.Character:GetAttribute("UsingSkill") == false then
			
			plr.Character:SetAttribute("UsingSkill",true) --
			canboost = false
			task.delay(boostcooldown,function()

				canboost = true
			end)

			animator:LoadAnimation(FLY_airjumpboost):Play()
			
			local cankeepboosting = true
			local BoostingHoldCheck = plr.Character.AttributeChanged:Connect(function(attributechanged)
				--connection to check if the player is still flying or if the boost is cancelled during .15 secs
				if cankeepboosting == false then
					return
				end
				if attributechanged == "Boostendtrigger" or plr.Character:GetAttribute("Flying") == false or plr.Character:GetAttribute("StunnTime") > 0 then
					--if the player stops flying or the boost is cancelled or player is stunned, we cancel the boost.
					plr.Character:SetAttribute("UsingSkill",false)
					 

					cankeepboosting = false
				end
			end)
			task.wait(0.15)
			BoostingHoldCheck:Disconnect() --We don't need to check anymore.
			if cankeepboosting == true then
				--Player hold the boosting input long enough, thus he gets to boost

				yflyaxis = 0 --player starts boosting without an up or down fly axis

				plr.Character:SetAttribute("UsingSkill",false)
				
				skillsmod.EnableBoost(plr.Character,true) --Handles the VFXs and SFXs.
			end
		end
	elseif inputstate == Enum.UserInputState.End  then
		--Goal: tell the flying system, if running, that the player stopped boosting
		
		plr.Character:SetAttribute("Boostendtrigger",not plr.Character:GetAttribute("Boostendtrigger"))
		if char:GetAttribute("Boosting") == true and char:GetAttribute("Flying") == true then
			skillsmod.EnableBoost(plr.Character,false)
		end




	end

	return Enum.ContextActionResult.Pass
end

--Binding actions to matching inputs for each platform for more compatibility.


cts:BindAction(FlightBoost,FlightBoostFunc,true,Enum.KeyCode.LeftShift)
cts:SetTitle(FlightBoost,"Boost")
cts:SetPosition(FlightBoost,UDim2.new(0, 30,0, 40))

cts:BindAction(jumpaction,SuperJumpFunc,true,Enum.KeyCode.E)
cts:SetTitle(jumpaction,"⏫")
cts:SetPosition(jumpaction,UDim2.new(0, 122,0, -100))

cts:BindAction(fly_action,FlyingFunc,true,Enum.KeyCode.T)
cts:SetTitle(fly_action,"fly")
cts:SetPosition(fly_action,UDim2.new( 0, 70,0, -20))

cts:BindAction(Downfly,DownFlyFunc,true,Enum.KeyCode.Z)
cts:SetTitle(Downfly,"↓")
cts:SetPosition(Downfly,UDim2.new(0, 122,0, 10))

cts:BindAction(UpFly,UpFlyFunc,true,Enum.KeyCode.Space)
cts:SetTitle(UpFly,"↑")
cts:SetPosition(UpFly,UDim2.new(0, 122,0, -50))
