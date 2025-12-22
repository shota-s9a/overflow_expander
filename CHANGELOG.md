## 0.0.1

* Initial release
* Basic expandable text widget with "Read more" / "Show less" functionality
* Customizable parameters:
  * `maxLines`: Maximum lines when collapsed
  * `expandText` / `collapseText`: Button text customization
  * `textStyle` / `linkStyle`: Style customization
  * `linkPrefix`: Prefix before the button (inline mode only)
  * `linkPosition`: Button position (inline / separate)
  * `initiallyExpanded`: Initial state
* Animation support:
  * `animation`: Enable/disable animation
  * `animationDuration`: Animation duration
  * `animationCurve`: Animation curve
* `ExpanderController` for external control
* `onExpandChanged` callback for state change notifications
* `showLink`: Hide built-in text button when using external controls
