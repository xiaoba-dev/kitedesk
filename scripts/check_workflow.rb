# Parse the actual YAML and exercise its final shell step without a runner.
require 'yaml'
require 'open3'
raw = File.read('.github/workflows/ci.yml')
workflow = YAML.safe_load(raw)
public_ci = File.file?('scripts/check_community.py')
events = public_ci ? %w[pull_request push workflow_dispatch] : %w[pull_request workflow_dispatch]
raise 'unexpected event' unless workflow.fetch('on').keys.sort == events
raise 'wrong base' unless workflow.dig('on', 'pull_request', 'branches') == ['main']
raise 'permissions' unless workflow['permissions'] == {'contents' => 'read'}
raise 'unsafe context' if raw.match?(/secrets\s*[.\[]|self-hosted|pull_request_target|upload-artifact|actions\/cache/i)
jobs = workflow.fetch('jobs')
raise 'unknown jobs' unless jobs.keys.sort == %w[checks gate mac]
jobs.each do |name, job|
  expected = name == 'mac' ? 'macos-15' : 'ubuntu-24.04'
  raise 'runner' unless job['runs-on'] == expected && job.fetch('timeout-minutes').between?(1, 20)
  raise 'permissions' if job.key?('permissions')
  unless public_ci
    prefix = name == 'gate' ? 'always() && ' : ''
    raise 'budget switch' unless job.fetch('if').start_with?(prefix + "vars.KITEDESK_PRIVATE_CI_ENABLED == 'true'")
  end
  job.fetch('steps').each do |step|
    if step.key?('uses')
      raise 'unexpected action' unless step['uses'].match?(/\Aactions\/checkout@[a-f0-9]{40}\z/)
      raise 'persistent credentials' unless step.dig('with', 'persist-credentials') == false
    else
      raise 'shell syntax' unless system('bash', '-n', '-c', step.fetch('run'))
    end
  end
end
raise 'incomplete gate' unless jobs.dig('gate', 'needs') == %w[checks mac] &&
                               jobs.dig('gate', 'if').start_with?('always()')
gate = jobs.fetch('gate').fetch('steps').last.fetch('run')
raise 'unsafe expression' if gate.include?('$' + '{{')
cases = [
  ['pull_request', 'success', 'true', 'success', true],
  ['pull_request', 'success', 'true', 'skipped', false],
  ['pull_request', 'success', 'false', 'skipped', true],
  ['pull_request', 'success', 'true', 'failure', false],
  ['pull_request', 'failure', 'false', 'skipped', false],
  ['pull_request', 'cancelled', 'true', 'success', false],
  ['pull_request', 'success', '', 'skipped', false],
  ['workflow_dispatch', 'success', 'false', 'skipped', false],
  ['workflow_dispatch', 'success', 'false', 'success', true]
]
cases << ['push', 'success', 'true', 'skipped', true] if public_ci
cases.each do |event, checks, swift, mac, expected|
  env = {'GITHUB_EVENT_NAME' => event, 'CHECKS' => checks, 'SWIFT' => swift, 'MAC' => mac}
  status = Open3.capture3(env, 'bash', '-c', gate).last
  raise 'unexpected gate result' unless status.success? == expected
end
puts "Workflow structure and #{cases.size} gate cases passed"
