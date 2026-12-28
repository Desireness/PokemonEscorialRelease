#===============================================================================
# Pantalla en negro al cargar la partida.
#
# Al montar el mapa, la pantalla todavía está congelada en negro y la base ya
# lanza :on_frame_update. Si algo sacaba un mensaje en ese momento
# ("Anteriormente, en El Escorial...", una llamada, el aviso de batería), el
# mensaje estaba ahí pero no se veía, y había que pasarlo a ciegas.
# Ahora esos avisos esperan a que el mapa esté en pantalla.
#===============================================================================
module EscorialMontandoMapa
  @montando = 0
  class << self
    def montando?; return @montando > 0; end

    def durante
      @montando += 1
      yield
    ensure
      @montando -= 1
    end
  end
end

class Scene_Map
  alias escorial_negro_createSpritesets createSpritesets unless method_defined?(:escorial_negro_createSpritesets)
  def createSpritesets(*args)
    EscorialMontandoMapa.durante { escorial_negro_createSpritesets(*args) }
  end
end

module EventHandlers
  class << self
    alias escorial_negro_trigger trigger unless method_defined?(:escorial_negro_trigger)
    def trigger(event, *args)
      if event == :on_frame_update && EscorialMontandoMapa.montando?
        # Esto no saca mensajes y conviene hacerlo antes de que se vea el mapa
        EscorialMapasRehechos.revisar if defined?(EscorialMapasRehechos)
        return
      end
      return escorial_negro_trigger(event, *args)
    end
  end
end
