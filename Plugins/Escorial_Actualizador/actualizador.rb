#===============================================================================
# Actualizador de Pokémon Escorial
# Al llegar a la pantalla de cargar partida, mira en GitHub si hay una versión
# nueva (version.txt). Si la hay, pregunta al jugador, cierra el juego y lanza
# actualizar.ps1, que descarga solo los archivos que han cambiado y vuelve a
# abrir el juego.
#
# Deja lo que ha pasado en "actualizador_log.txt" (en la carpeta del juego).
# Para que NO salte en tu copia de desarrollo, crea un archivo vacío llamado
# "no_actualizar.txt" en la carpeta del juego (está en el .gitignore).
#===============================================================================
module PokeUpdater
  REPO_RAW = "https://raw.githubusercontent.com/Desireness/PokemonEscorialRelease/main/"
  VERSION_RE = /\A\d+(\.\d+)*\z/

  def self.log(text)
    File.open("actualizador_log.txt", "a") { |f| f.puts("[#{Time.now.strftime('%Y-%m-%d %H:%M:%S')}] #{text}") }
  rescue StandardError
  end

  def self.clean(s)
    return s.to_s.force_encoding("UTF-8").sub("﻿", "").strip
  rescue StandardError
    return s.to_s.strip
  end

  def self.local_version
    return File.exist?("version.txt") ? clean(File.read("version.txt")) : "0"
  end

  def self.newer?(remote, local)
    return (remote.split(".").map(&:to_i) <=> local.split(".").map(&:to_i)) > 0
  end

  # 1º intenta con el descargador del propio juego; si falla, con PowerShell.
  def self.remote_version
    url = REPO_RAW + "version.txt?t=#{Time.now.to_i}"
    s = clean(pbDownloadToString(url)) rescue ""
    log("Descarga interna: #{s.inspect}")
    return s if s =~ VERSION_RE
    ps = "powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -Command " +
         "\"[Net.ServicePointManager]::SecurityProtocol='Tls12';" +
         "(New-Object Net.WebClient).DownloadString('#{url}')\""
    s = clean(`#{ps}`) rescue ""
    log("Descarga con PowerShell: #{s.inspect}")
    return s
  end

  def self.check_for_updates
    return if File.exist?("no_actualizar.txt")
    if !File.exist?("actualizar.ps1")
      log("Falta actualizar.ps1, no se comprueba nada.")
      return
    end
    local = local_version
    remote = remote_version
    log("Versión local: #{local.inspect} / versión en GitHub: #{remote.inspect}")
    return if remote !~ VERSION_RE
    return if !newer?(remote, local)
    msg = _INTL("¡Hay una nueva versión de Pokémon Escorial! (v{1} → v{2})\n¿Quieres actualizar ahora?", local, remote)
    if !pbConfirmMessage(msg)
      log("El jugador ha dicho que no.")
      return
    end
    pbMessage(_INTL("El juego se cerrará, se descargará la actualización y se volverá a abrir solo.\nTu partida guardada no se toca."))
    dir = Dir.pwd.gsub("/", "\\")
    cmd = "start \"Actualizador\" powershell -NoProfile -ExecutionPolicy Bypass " +
          "-File \"#{dir}\\actualizar.ps1\" -GameDir \"#{dir}\" -WaitPid #{Process.pid}"
    log("Lanzando: #{cmd}")
    system(cmd)
    Kernel.exit!(0)
  rescue StandardError => e
    log("Error: #{e.class}: #{e.message}")
  end
end
