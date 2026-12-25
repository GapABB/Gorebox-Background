local scene = EnvironmentMaster.GetCurrentScene()
local configtable = json.parse(File.ImportFile("GBPP/Config.json"))

function Start()
    scene = EnvironmentMaster.GetCurrentScene()
    if scene == "sys_Menu" then
        MenuSetup()
    end
end

function OnSceneLoaded()
    scene = EnvironmentMaster.GetCurrentScene()
    if scene == "sys_Menu" then
        MenuSetup()
    end
end

function MenuSetup()
    local Menu = GameObject.FindAllByComponent("GoreBoxMenu")[1]

    local Light = GameObject.FindByName("Directional Light").GetComponent("UnityEngine.Light")
    Light.SetField("color", Vector4.new(0.75, 0.75, 1, 1))

    function LoadOldBG()
        local BGTextures = File.GetAllFiles("GBPP/Icons/OldBGTextures")
        local BGTexture = BGTextures[math.random(1, #BGTextures)]

        local Oldbg = GameObject.Create("OldBG")
        local Canvas = Oldbg.AddComponent("Canvas")
        local Image = Oldbg.AddComponent("UnityEngine.UI.Image")
        Image.SetField("sprite", Importer.ImportTexture("Icons/OldBGTextures/" .. BGTexture).ToSprite())
        Image.SetField("color", Vector4.new(1, 1, 1, 1))
        Oldbg.Transform.Position = Vector3.new(100, 100, 15)
        Oldbg.Transform.LocalScale = Vector3.new(0.45, 0.25, 0.3)

        local Cam = GameObject.Create("Camera")
        Cam.Transform.Position = Vector3.new(100, 100, 0)
        Cam.Transform.SetParent(Oldbg.Transform)
        Cam.AddComponent("Camera")
    end

    if configtable.OldBGActive == true then
        LoadOldBG()
    end

    local CustomBGtoggle = GameObject.Copy(Menu.Transform.Find("WidgetMaster/0Main/ButtonBottomHolder/Play").GameObject)
    CustomBGtoggle.Transform.SetParent(Menu.Transform.Find("WidgetMaster/2Settings/GraphicsHolder/Scroll View/Viewport/Content"))
    CustomBGtoggle.Transform.Find("Text (TMP)").LocalScale = Vector3.New(0.5, 0.5, 0.5)
    CustomBGtoggle.Transform.Find("Text (TMP)").GameObject.RemoveComponent("Localizer")
    CustomBGtoggle.Transform.Find("Text (TMP)").GameObject.GetComponent("TMPro.TextMeshProUGUI").SetField("text", "<color=yellow>Old Background [May cause bugs]")

    local BGButton = CustomBGtoggle.GetComponent("UnityEngine.UI.Button")
    BGButton.SetField("m_OnClick", nil)
    BGButton.GetField("m_OnClick").AddListener(function()
        Menu.GetComponent("AudioSource").CallMethod("Play")
        if GameObject.FindByName("OldBG") == nil then
            configtable.OldBGActive = true
            File.ExportFile("Config.json", json.serialize(configtable))
            LoadOldBG()
        else
            configtable.OldBGActive = false
            File.ExportFile("Config.json", json.serialize(configtable))
            GameObject.FindByName("OldBG").Destroy()
        end
    end)
end