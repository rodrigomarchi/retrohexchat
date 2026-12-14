defmodule RetroHexChatWeb.ProgramSheets do
  @moduledoc """
  What the sheet of a program of the desktop says — Hex Paint, ASCII Art, Hex
  Radio (`Components.UI.ProgramSheet`): the sheet the chat opens from the
  program's "?" and its public page shows (`/paint`, `/ascii-art`, `/radio`).
  One text for both, so the page and the window never say two things.

  A sheet is looked up by the program's desktop window id; the pictures are
  `make tools.shots`'s (`Site.Pages.Accessory.shot/1`).
  """

  use Gettext, backend: RetroHexChatWeb.Gettext

  alias RetroHexChatWeb.Site.Pages.Accessory

  @typedoc "A picture and the words that describe it."
  @type picture :: %{shot: map(), alt: String.t()}

  @typedoc """
  A program's sheet: its desktop `window` and visitor `feature`, the `prefix`
  of its test ids and heading id, its `icon` and `name`, the `title` and
  `paragraph` its first tab opens on with its `picture`, the second tab
  (`pane`), the help topics of the last, and its Open button's `open_label`.
  """
  @type sheet :: %{
          window: String.t(),
          feature: atom(),
          prefix: String.t(),
          icon: atom(),
          name: String.t(),
          title: String.t(),
          paragraph: [String.t()],
          picture: picture(),
          pane: %{
            id: String.t(),
            label: String.t(),
            icon: atom(),
            paragraph: [String.t()],
            picture: picture()
          },
          help: [String.t()],
          open_label: String.t()
        }

  @windows ~w(paint ascii-art radio)

  @doc "The desktop windows that have a sheet."
  @spec windows() :: [String.t()]
  def windows, do: @windows

  @doc "The sheet of the program whose desktop window is `window`, in the reader's language."
  @spec get(String.t()) :: sheet()
  def get("paint") do
    %{
      window: "paint",
      feature: :paint,
      prefix: "paint",
      icon: :icon_paint,
      name: "Hex Paint",
      title: dgettext("landing", "Draw pixel art and share it in the chat"),
      paragraph: [
        dgettext(
          "landing",
          "Hex Paint is a pixel drawing program that opens on the chat's desktop."
        ),
        dgettext(
          "landing",
          "Draw on a grid of 32, 64 or 128 pixels in the sixteen colours of the chat."
        ),
        dgettext(
          "landing",
          "Use a pencil, lines, rectangles, ellipses and a fill, and undo any stroke."
        ),
        dgettext(
          "landing",
          "When it is ready, post it to a channel or a friend with a line of text, or save it as a PNG."
        )
      ],
      picture:
        picture(
          "paint",
          dgettext("landing", "Hex Paint open on a pixel-art heart over a starry night")
        ),
      pane: %{
        id: "chat",
        label: dgettext("landing", "In the chat"),
        icon: :icon_chat,
        paragraph: [
          dgettext(
            "landing",
            "A drawing arrives in the conversation as a picture, every pixel a sharp square."
          ),
          dgettext(
            "landing",
            "Turn it into text art with ASCII Art and it arrives as coloured characters instead."
          )
        ],
        picture: in_chat()
      },
      help: ~w(ui-hex-paint cmd-paint ui-ascii-art keyboard-shortcuts),
      open_label: dgettext("landing", "Open Hex Paint")
    }
  end

  def get("ascii-art") do
    %{
      window: "ascii-art",
      feature: :ascii_art,
      prefix: "ascii-art",
      icon: :icon_ascii_art,
      name: dgettext("landing", "ASCII Art"),
      title: dgettext("landing", "Make ASCII art in mIRC colours"),
      paragraph: [
        dgettext("landing", "ASCII Art turns a word into a big banner made of text characters."),
        dgettext(
          "landing",
          "Choose blocks, hashes or a shadow, and colour it in one colour, a rainbow or two tones."
        ),
        dgettext(
          "landing",
          "It also turns a picture or a Hex Paint drawing into coloured characters."
        ),
        dgettext(
          "landing",
          "Post the art to a chat room as one message, or copy it with its mIRC colour codes."
        )
      ],
      picture:
        picture(
          "ascii_art",
          dgettext("landing", "The word RETRO as a rainbow banner made of text characters")
        ),
      pane: %{
        id: "chat",
        label: dgettext("landing", "In the chat"),
        icon: :icon_chat,
        paragraph: [
          dgettext(
            "landing",
            "Text art arrives as one message, every character in its column, so nobody's screen fills with a flood of lines."
          ),
          dgettext(
            "landing",
            "A picture you turn into art stays on your computer: only the characters are posted."
          )
        ],
        picture: in_chat()
      },
      help: ~w(ui-ascii-art cmd-ascii ui-hex-paint formatting-colors),
      open_label: dgettext("landing", "Open ASCII Art")
    }
  end

  def get("radio") do
    %{
      window: "radio",
      feature: :radio,
      prefix: "radio",
      icon: :icon_radio,
      name: "Hex Radio",
      title: dgettext("landing", "Listen to internet radio in a retro player"),
      paragraph: [
        dgettext(
          "landing",
          "Hex Radio is an internet radio player that opens on the chat's desktop."
        ),
        dgettext(
          "landing",
          "Choose from thousands of stations around the world: the most played, a genre from chiptune to jazz, or a station by its name."
        ),
        dgettext(
          "landing",
          "Star the ones you like, and keep listening while you chat in another window."
        )
      ],
      picture:
        picture(
          "radio",
          dgettext("landing", "Hex Radio playing a chiptune station, its spectrum lit in green")
        ),
      pane: %{
        id: "sound",
        label: dgettext("landing", "Spectrum and equalizer"),
        icon: :icon_equalizer,
        paragraph: [
          dgettext(
            "landing",
            "The display draws the music as a spectrum of bars or as an oscilloscope line."
          ),
          dgettext(
            "landing",
            "Open the ten-band equalizer to raise the bass or soften the treble, and put it back to flat with one click."
          )
        ],
        picture:
          picture(
            "radio_equalizer",
            dgettext("landing", "Hex Radio with its ten-band equalizer open under the spectrum")
          )
      },
      help: ~w(ui-hex-radio cmd-radio keyboard-shortcuts),
      open_label: dgettext("landing", "Open Hex Radio")
    }
  end

  defp in_chat,
    do:
      picture(
        "in_chat",
        dgettext(
          "landing",
          "A channel with a pixel-art heart and a rainbow text banner posted in it"
        )
      )

  defp picture(name, alt), do: %{shot: Accessory.shot(name), alt: alt}
end
