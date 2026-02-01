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
    
    DebugPrint('Opening fine menu for player:', targetPlayer)
    
    -- Input nativo do QBCore
    local dialog = exports['qb-input']:ShowInput({
        header = "💰 Aplicar Multa",
        submitText = "Aplicar",
        inputs = {
            {
                text = Config.Locale.enter_amount,
                name = "amount",
                type = "number",
                isRequired = true,
                default = ""
            },
            {
                text = "Motivo (opcional)",
                name = "reason",
                type = "text",
                isRequired = false,
                default = ""
            }
        }
    })
    
    if dialog then
        local amount = tonumber(dialog.amount)
        local reason = dialog.reason or "Não especificado"
        
        if not amount or amount <= 0 then
            QBCore.Functions.Notify(Config.Locale.invalid_amount, 'error')
            DebugPrint('Error: Invalid amount entered:', dialog.amount)
            return
        end
        
        DebugPrint('Applying fine - Target:', targetPlayer, 'Amount:', amount, 'Reason:', reason)
        
        -- Envia para o servidor
        TriggerServerEvent('police:server:applyFine', targetPlayer, amount, reason)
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