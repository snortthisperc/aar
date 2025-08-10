-- Simple Admin Report - ULX Integration (Optional)

if not ulx then return end

function ulx.sarreload(calling_ply)
    if SERVER then
        for _, ply in pairs(player.GetAll()) do
            if SAR.IsStaff(ply) then
                net.Start("SAR_UpdateReports")
                net.WriteTable(SAR.Reports or {})
                net.Send(ply)
            end
        end
        
        ulx.fancyLogAdmin(calling_ply, "#A reloaded SAR reports")
    end
end

local sarreload = ulx.command("SAR", "ulx sarreload", ulx.sarreload, "!sarreload")
sarreload:defaultAccess(ULib.ACCESS_ADMIN)
sarreload:help("Reload SAR report displays for all staff")
