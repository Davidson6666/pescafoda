-- ClimaServer: dono do relógio e do clima. Só publica atributos no workspace; cada cliente desenha.
local Lighting=game:GetService("Lighting")
local W=require(game.ReplicatedStorage.Shared.Config.WorldConfig)
local rng=Random.new()
workspace:SetAttribute("Clima","Limpo") workspace:SetAttribute("Dia",1) workspace:SetAttribute("LuaCheia",false)
Lighting.ClockTime=W.HoraInicial
local function sorteia()
	local tot=0 for _,c in W.Clima do tot+=c.peso end
	local r=rng:NextNumber()*tot for n,c in W.Clima do r-=c.peso if r<=0 then return n end end return "Limpo"
end
task.spawn(function()
	task.wait(120) -- os primeiros minutos são sempre de tempo bom
	while true do workspace:SetAttribute("Clima",sorteia()) task.wait(rng:NextInteger(W.DuracaoClima[1],W.DuracaoClima[2])) end
end)
while true do
	local dt=task.wait(0.5)
	local h=Lighting.ClockTime+dt*24/W.DuracaoDoDia
	if h>=24 then h-=24 local d=workspace:GetAttribute("Dia")+1 workspace:SetAttribute("Dia",d) end
	Lighting.ClockTime=h
	-- lua cheia a cada 4 noites: gatilho do Santuário da Raia
	workspace:SetAttribute("LuaCheia",(h>=18.5 or h<5.5) and workspace:GetAttribute("Dia")%4==0)
end
