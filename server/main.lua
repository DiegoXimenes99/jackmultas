local QBCore = exports['qb-core']:GetCoreObject()

-- Função para enviar log ao Discord
local function SendDiscordLog(officer, target, amount, reason)
    -- Verifica se o webhook está configurado
    if not Config.Webhook or Config.Webhook == '' then
        DebugPrint('Error: Webhook URL not configured')
        return
    end
    
    local officerData = QBCore.Functions.GetPlayer(officer)
    local targetData = QBCore.Functions.GetPlayer(target)
    
    if not officerData or not targetData then
        DebugPrint('Error: Could not get player data for Discord log')
        return
    end
    
    -- Dados seguros para evitar erros
    local officerName = (officerData.PlayerData.charinfo.firstname or 'N/A') .. ' ' .. (officerData.PlayerData.charinfo.lastname or 'N/A')
    local targetName = (targetData.PlayerData.charinfo.firstname or 'N/A') .. ' ' .. (targetData.PlayerData.charinfo.lastname or 'N/A')
    local officerSteam = officerData.PlayerData.steam or officerData.PlayerData.license or 'N/A'
    local targetSteam = targetData.PlayerData.steam or targetData.PlayerData.license or 'N/A'
    
    local embed = {
        {
            title = Config.DiscordConfig.title,
            color = Config.DiscordConfig.color,
            thumbnail = {
                url = Config.DiscordConfig.thumbnail
            },
            fields = {
                {
                    name = '👮 Policial',
                    value = string.format('**Nome:** %s\n**ID:** %s\n**Steam:** %s',
                        officerName,
                        officer,
                        officerSteam
                    ),
                    inline = true
                },
                {
                    name = '👤 Multado',
                    value = string.format('**Nome:** %s\n**ID:** %s\n**Steam:** %s',
                        targetName,
                        target,
                        targetSteam
                    ),
                    inline = true
                },
                {
                    name = '💰 Valor da Multa',
                    value = 'R$ ' .. QBCore.Shared.CommaValue(amount),
                    inline = false
                },
                {
                    name = '📝 Motivo',
                    value = reason or 'Não especificado',
                    inline = false
                }
            },
            footer = {
                text = Config.DiscordConfig.footer .. ' | ' .. os.date('%d/%m/%Y às %H:%M:%S')
            },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }
    }
    
    local payload = {
        username = 'Sistema de Multas',
        avatar_url = 'https://i.imgur.com/wJKXq6L.png',
        embeds = embed
    }
    
    DebugPrint('Sending Discord webhook...')
    DebugPrint('Webhook URL:', Config.Webhook)
    DebugPrint('Payload:', json.encode(payload))
    
    PerformHttpRequest(Config.Webhook, function(err, text, headers)
        DebugPrint('Webhook response - Status:', err, 'Text:', text)
        if err == 200 or err == 204 then
            DebugPrint('Discord log sent successfully!')
        else
            DebugPrint('Discord webhook error - Status:', err)
            DebugPrint('Response text:', text)
            DebugPrint('Response headers:', json.encode(headers or {}))
        end
    end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json',
        ['User-Agent'] = 'FiveM-Webhook'
    })
end

-- Evento para aplicar multa
RegisterNetEvent('police:server:applyFine', function(targetId, amount, reason)
    local src = source
    local officer = QBCore.Functions.GetPlayer(src)
    local target = QBCore.Functions.GetPlayer(targetId)
    
    DebugPrint('====== FINE APPLICATION START ======')
    DebugPrint('Officer ID:', src)
    DebugPrint('Target ID:', targetId)
    DebugPrint('Amount:', amount)
    DebugPrint('Reason:', reason)
    
    -- Validações
    if not officer then
        DebugPrint('Error: Officer data not found')
        return
    end
    
    if officer.PlayerData.job.name ~= Config.PoliceJob then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.no_permission, 'error')
        DebugPrint('Error: Officer does not have police job - Current job:', officer.PlayerData.job.name)
        return
    end
    
    if not target then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.no_player_nearby, 'error')
        DebugPrint('Error: Target player not found')
        return
    end
    
    if not amount or amount <= 0 then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.invalid_amount, 'error')
        DebugPrint('Error: Invalid amount -', amount)
        return
    end
    
    -- Verifica se o jogador tem dinheiro suficiente
    local targetMoney = target.PlayerData.money['bank'] or 0
    DebugPrint('Target bank balance:', targetMoney)
    
    if targetMoney < amount then
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.insufficient_funds, 'error')
        DebugPrint('Error: Insufficient funds - Has:', targetMoney, 'Needs:', amount)
        return
    end
    
    -- Remove o dinheiro do banco (SEM autorização)
    local removed = target.Functions.RemoveMoney('bank', amount, 'police-fine')
    
    if removed then
        DebugPrint('Money removed successfully from target')
        
        -- Notifica os jogadores
        TriggerClientEvent('QBCore:Notify', src, Config.Locale.fine_applied:format(QBCore.Shared.CommaValue(amount)), 'success')
        TriggerClientEvent('police:client:receiveFine', targetId, amount)
        
        -- Envia log para Discord
        SendDiscordLog(src, targetId, amount, reason)
        
        DebugPrint('====== FINE APPLICATION SUCCESS ======')
    else
        TriggerClientEvent('QBCore:Notify', src, 'Erro ao remover dinheiro do jogador!', 'error')
        DebugPrint('Error: Failed to remove money from target')
        DebugPrint('====== FINE APPLICATION FAILED ======')
    end
end)

DebugPrint('Server script loaded successfully')

-- Comando para testar o webhook (apenas para debug)
if Config.Debug then
    RegisterCommand('testwebook', function(source, args)
        local src = source
        local player = QBCore.Functions.GetPlayer(src)
        
        if not player or player.PlayerData.job.name ~= Config.PoliceJob then
            TriggerClientEvent('QBCore:Notify', src, 'Apenas policiais podem testar o webhook!', 'error')
            return
        end
        
        DebugPrint('Testing webhook...')
        
        -- Teste simples do webhook
        local testEmbed = {
            {
                title = '🧪 Teste do Webhook',
                color = 3447003, -- Azul
                description = 'Este é um teste do sistema de webhook.',
                fields = {
                    {
                        name = 'Status',
                        value = 'Teste executado com sucesso!',
                        inline = false
                    }
                },
                footer = {
                    text = 'Sistema de Multas - Teste | ' .. os.date('%d/%m/%Y às %H:%M:%S')
                },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
            }
        }
        
        local payload = {
            username = 'Sistema de Multas - Teste',
            embeds = testEmbed
        }
        
        PerformHttpRequest(Config.Webhook, function(err, text, headers)
            DebugPrint('Test webhook response - Status:', err, 'Text:', text)
            if err == 200 or err == 204 then
                TriggerClientEvent('QBCore:Notify', src, 'Webhook testado com sucesso! Verifique o Discord.', 'success')
                DebugPrint('Test webhook sent successfully!')
            else
                TriggerClientEvent('QBCore:Notify', src, 'Erro no webhook! Status: ' .. err, 'error')
                DebugPrint('Test webhook error - Status:', err, 'Response:', text)
            end
        end, 'POST', json.encode(payload), {
            ['Content-Type'] = 'application/json',
            ['User-Agent'] = 'FiveM-Webhook-Test'
        })
        
    end, false)
end