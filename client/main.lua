local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = {}

-- Atualiza dados do jogador
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
    DebugPrint('Player loaded:', PlayerData.citizenid)
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
    DebugPrint('Job updated:', JobInfo.name)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        PlayerData = QBCore.Functions.GetPlayerData()
        SetupTargets()
        DebugPrint('Resource started, targets setup complete')
    end
end)

-- Configuração do ox_target
function SetupTargets()
    DebugPrint('Setting up ox_target for players...')
    
    exports.ox_target:addGlobalPlayer({
        {
            name = 'apply_fine',
            icon = 'fas fa-file-invoice-dollar',
            label = 'Aplicar Multa',
            canInteract = function(entity)
                local hasPermission = PlayerData.job and PlayerData.job.name == Config.PoliceJob
                DebugPrint('Can interact check - Job:', PlayerData.job and PlayerData.job.name or 'none', 'HasPermission:', hasPermission)
                return hasPermission
            end,
            onSelect = function(data)
                local target = data.entity
                DebugPrint('Target selected:', target)
                OpenFineMenu(target)
            end
        }
    })
end

-- Abre o menu para aplicar multa
function OpenFineMenu(target)
    local targetPlayer = GetPlayerServerId(NetworkGetPlayerIndexFromPed(target))
    
    if not targetPlayer or targetPlayer == 0 then
        QBCore.Functions.Notify(Config.Locale.no_player_nearby, 'error')
        DebugPrint('Error: No valid target player found')
        return
    end
    
    DebugPrint('Opening multi-select fine menu for player:', targetPlayer)
    
    -- Monta as opções para o ox_lib
    local options = {}
    for i, fine in ipairs(Config.Fines) do
        table.insert(options, {
            label = string.format("%s (R$ %s)", fine.label, QBCore.Shared.CommaValue(fine.value)),
            value = i
        })
    end

    -- Usando ox_lib para um menu de seleção múltipla mais moderno
    local input = lib.inputDialog('🚔 Código de Trânsito', {
        {
            type = 'select',
            label = 'Selecione as Infrações',
            options = options,
            multiple = true,
            required = true
        },
        {
            type = 'textarea',
            label = 'Observações Adicionais',
            placeholder = 'Detalhes do ocorrido...',
            required = false
        }
    })

    if input and input[1] then
        local selectedIndexes = input[1]
        local observation = input[2] or "Sem observações"
        local totalAmount = 0
        local reasons = {}

        for _, index in ipairs(selectedIndexes) do
            local fine = Config.Fines[index]
            if fine then
                totalAmount = totalAmount + fine.value
                table.insert(reasons, fine.label)
            end
        end

        local finalReason = table.concat(reasons, ", ")
        if observation ~= "" then
            finalReason = finalReason .. " | Obs: " .. observation
        end

        if #selectedIndexes == 0 then
            QBCore.Functions.Notify(Config.Locale.invalid_amount, 'error')
            return
        end

        DebugPrint('Triggering server event for fine application - Target:', targetPlayer, 'Indexes:', json.encode(selectedIndexes))
        
        -- Envia os ÍNDICES para o servidor. O servidor calculará o valor real (mais seguro contra exploits)
        TriggerServerEvent('police:server:applyFine', targetPlayer, selectedIndexes, observation)
    else
        QBCore.Functions.Notify(Config.Locale.cancel, 'error')
        DebugPrint('Fine application cancelled')
    end
end

-- Recebe notificação de multa
RegisterNetEvent('police:client:receiveFine', function(amount)
    DebugPrint('Received fine notification - Amount:', amount)
    
    -- Mostra notificação
    QBCore.Functions.Notify(Config.Locale.fine_received:format(QBCore.Shared.CommaValue(amount)), 'error', 8000)
    
    -- Mostra a imagem da multa com o valor
    SendNUIMessage({
        action = 'showFine',
        amount = amount
    })
end)

-- Setup inicial
CreateThread(function()
    Wait(1000)
    SetupTargets()
end)