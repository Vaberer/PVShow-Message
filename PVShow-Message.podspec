Pod::Spec.new do |s|
  s.name = 'PVShow-Message'
  s.version = '2.0.0'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.summary = 'Queued toast messages with a tap event for SwiftUI and UIKit, in Swift 6.'
  s.description = <<-DESC
    Shows short messages over your app, one after another, and tells you which one was tapped.
    A SwiftUI environment action and view modifier, and the UIKit API from 1.x.
    Swift 6 with strict concurrency, Dynamic Type, VoiceOver announcements and Reduce Motion.
  DESC
  s.homepage = 'https://github.com/Vaberer/PVShow-Message'
  s.screenshots = 'https://raw.githubusercontent.com/Vaberer/PVShow-Message/master/resources/pvshow_message.gif'
  s.authors = { 'Patrik Vaberer' => 'patrik.vaberer@gmail.com' }
  s.source = { :git => 'https://github.com/Vaberer/PVShow-Message.git', :tag => s.version.to_s }

  s.swift_versions = ['6.0']
  s.ios.deployment_target = '15.0'

  s.source_files = 'Sources/PVShow_Message/**/*.swift'
  s.frameworks = 'UIKit', 'SwiftUI'
end
