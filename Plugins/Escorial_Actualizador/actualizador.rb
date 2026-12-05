#===============================================================================
# Actualizador de Pokémon Escorial
# Al llegar a la pantalla de cargar partida, mira en GitHub si hay una versión
# nueva (version.txt). Si la hay, pregunta al jugador, cierra el juego y lanza
# actualizar.ps1, que descarga solo los archivos que han cambiado y vuelve a
# abrir el juego.
#
# Para que NO salte en tu copia de desarrollo, crea un archivo vacío llamado
# "no_actualizar.txt" en la carpeta del juego (está en el .gitignore).
#===============================================================================
module PokeUpdater
  REPO_RAW = "https://raw.githubusercontent.com/Desireness/PokemonEscorialRelease/main/"

  def self.local_version
    return File.exist?("version.txt") ? File.read("version.txt").strip : "0"
  end

  def self.newer?(remote, local)
    a = remote.split(".").map(&:to_i)
    b = local.split(".").map(&:to_i)
    return (a <=> b) > 0
  end

  def self.check_for_updates
    return if File.exist?("no_actualizar.txt")
    return if !File.exist?("actualizar.ps1")
    remote = pbDownloadToString(REPO_RAW + "version.txt?t=#{Time.now.to_i}").to_s.strip
    return if remote.empty? || remote !~ /\A\d+(\.\d+)*\z/
    local = local_version
    return if !newer?(remote, local)
    msg = _INTL("¡Hay una nueva versión de Pokémon Escorial! (v{1} → v{2})\n¿Quieres actualizar ahora?", local, remote)
    return if !pbConfirmMessage(msg)
    pbMessage(_INTL("El juego se cerrará, se descargará la actualización y se volverá a abrir solo.\nTu partida guardada no se toca."))
    dir = Dir.pwd.gsub("/", "\\")
    cmd = "start \"Actualizador\" powershell -NoProfile -ExecutionPolicy Bypass " +
          "-File \"#{dir}\\actualizar.ps1\" -GameDir \"#{dir}\" -WaitPid #{Process.pid}"
    system(cmd)
    Kernel.exit!(0)
  rescue StandardError
    # Sin internet o GitHub caído: se juega con la versión actual.
  end
end
