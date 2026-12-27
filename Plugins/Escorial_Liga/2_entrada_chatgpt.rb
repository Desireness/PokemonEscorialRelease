#===============================================================================
# Pokémon Escorial - Entrada animada de ChatGPT en combate
# Fotogramas: Graphics/Trainers/CHATGPT_anim.png, todos del ancho de CHATGPT.png.
#===============================================================================
module EscorialEntradaGPT
  TIPO    = :CHATGPT
  ARCHIVO = "Graphics/Trainers/CHATGPT_anim"
  ANCHO   = 150
  # [fotograma, milisegundos]: capa y Poké Ball, parpadeo y glitch
  ENTRADA = [[0, 250], [1, 70], [2, 80], [3, 80], [4, 85], [5, 90], [6, 90], [7, 90], [8, 100],
             [9, 110], [10, 110], [0, 300], [11, 90], [0, 250], [12, 70], [13, 70], [14, 70],
             [15, 70], [16, 70], [17, 70], [18, 70], [19, 70], [20, 70]]
  # Después se repite: quieto y un fallo corto
  BUCLE   = [[0, 2200], [21, 70], [22, 70], [23, 70]]

  module_function

  def fotograma(ms)
    total = ENTRADA.sum { |f| f[1] }
    lista = ENTRADA
    if ms >= total
      lista = BUCLE
      ms = (ms - total) % BUCLE.sum { |f| f[1] }
    end
    lista.each do |f, dura|
      return f if ms < dura
      ms -= dura
    end
    return 0
  end

  def cargar
    return nil if !pbResolveBitmap(ARCHIVO)
    tira = Bitmap.new(ARCHIVO)
    lista = []
    (tira.width / ANCHO).times do |i|
      b = Bitmap.new(ANCHO, tira.height)
      b.blt(0, 0, tira, Rect.new(i * ANCHO, 0, ANCHO, tira.height))
      lista.push(b)
    end
    tira.dispose
    return lista
  end
end

class Battle::Scene
  alias escorial_gpt_pbGraphicsUpdate pbGraphicsUpdate unless method_defined?(:escorial_gpt_pbGraphicsUpdate)
  def pbGraphicsUpdate
    escorial_gpt_pbGraphicsUpdate
    escorial_gpt_anima
  end

  alias escorial_gpt_pbDisposeSprites pbDisposeSprites unless method_defined?(:escorial_gpt_pbDisposeSprites)
  def pbDisposeSprites
    escorial_gpt_pbDisposeSprites
    @gpt_fotos.each { |b| b.dispose if !b.disposed? } if @gpt_fotos
    @gpt_fotos = nil
  end

  def escorial_gpt_anima
    return if !@battle || !@battle.trainerBattle? || !@sprites
    return if @battle.opponent[0].trainer_type != EscorialEntradaGPT::TIPO
    spr = @sprites["trainer_1"]
    return if !spr || spr.disposed? || !spr.visible
    @gpt_fotos ||= EscorialEntradaGPT.cargar || []
    return if @gpt_fotos.empty?
    # Empieza cuando ha terminado de deslizarse
    if spr.x != @gpt_x
      @gpt_x = spr.x
      @gpt_quieto = 0
      @gpt_inicio = nil
    else
      @gpt_quieto += 1
      @gpt_inicio ||= System.uptime if @gpt_quieto >= 3
    end
    i = (@gpt_inicio) ? EscorialEntradaGPT.fotograma((System.uptime - @gpt_inicio) * 1000) : 0
    foto = @gpt_fotos[i] || @gpt_fotos[0]
    spr.bitmap = foto if spr.bitmap != foto
  end
end
