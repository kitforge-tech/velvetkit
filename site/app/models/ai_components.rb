# The AI components: what each one is for, and whether it is in the registry
# yet. A component is available once its name is in the registry (so it has a
# page of its own); everything else is planned. The list follows shadcn's AI
# elements, plus the parts an assistant inside a whole app needs that they
# don't cover, under "Beyond the chat". See issue #41.
class AiComponents
  # `built_with` names the component a pattern is made of, when it has no
  # component of its own: Confirmation is an Item with two buttons, as in
  # shadcn, so it is available once Item is, and its page is Item's. The parts
  # under "Beyond the chat" and the Questionnaire have no shadcn page to follow,
  # so each is a recipe of parts the kit already has, until a real feature asks
  # for more.
  Entry = Data.define(:name, :title, :job, :group, :built_with) do
    def initialize(name:, title:, job:, group:, built_with: nil) = super

    def recipe? = built_with.present?

    def component_name = built_with || name

    def available? = ComponentDoc.names.include?(component_name)

    def anchor = (name.dasherize if recipe?)
  end

  GROUPS = [ "Chat", "Agent steps", "Content", "Beyond the chat" ].freeze

  ENTRIES = [
    Entry.new("bubble", "Bubble", "The surface of one message, with reactions and grouping.", "Chat"),
    Entry.new("message", "Message", "One turn: the person's message, or the agent's reply with its actions.", "Chat"),
    Entry.new("prompt_input", "Prompt Input", "A message field that grows, with a send button that becomes Stop while the agent works.", "Chat"),
    Entry.new("message_scroller", "Message Scroller", "Follows the reply as it streams, and stops when the reader scrolls away.", "Chat"),
    Entry.new("suggestion", "Suggestion", "A short prompt to send in one click.", "Chat"),
    Entry.new("marker", "Marker", "A status line or a date between messages.", "Chat"),
    Entry.new("trace", "Trace", "The steps an agent takes in a turn, running, done or failed.", "Agent steps"),
    Entry.new("confirmation", "Confirmation", "Approve or deny an action before the agent runs it.", "Agent steps", "item"),
    Entry.new("inline_citation", "Inline Citation", "A source in the sentence. Hover to preview it, or select it to open it.", "Agent steps"),
    Entry.new("questionnaire", "Questionnaire", "The agent asks the person a structured question.", "Agent steps", "radio_group"),
    Entry.new("code_block", "Code Block", "Code or a command with a copy button. Add your own highlighter for colours.", "Content"),
    Entry.new("attachment", "Attachment", "A file chip with its upload state.", "Content"),
    Entry.new("context_chip", "Context Chip", "Shows what the assistant can see on this page, such as one record.", "Beyond the chat", "badge"),
    Entry.new("agent_picker", "Agent Picker", "Choose an agent by its name and what it does.", "Beyond the chat", "menu"),
    Entry.new("inline_action", "Inline Action", "A button on content, such as Summarize, that shows the result under it.", "Beyond the chat", "button")
  ].freeze

  def self.all = ENTRIES

  def self.available = ENTRIES.select(&:available?)

  # Components of their own, which the sidebar's general list leaves out.
  def self.component_names = available.reject(&:recipe?).map(&:name)

  def self.grouped = ENTRIES.group_by(&:group).slice(*GROUPS)
end
