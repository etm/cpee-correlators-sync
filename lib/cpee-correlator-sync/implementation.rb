#!/usr/bin/ruby
#
# This file is part of CPEE-CORRELATOR-SYNC.
#
# CPEE-CORRELATOR-SYNC is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by the Free
# Software Foundation, either version 3 of the License, or (at your option) any
# later version.
#
# CPEE-CORRELATOR-SYNC is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
# FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
# details.
#
# You should have received a copy of the GNU General Public License along with
# CPEE-CORRELATOR-SYNC (file LICENSE in the main directory). If not, see
# <http://www.gnu.org/licenses/>.

require 'riddl/server'
require 'riddl/client'

module CPEE
  module Correlator
    module Sync
      SERVER = File.expand_path(File.join(__dir__,'implementation.xml'))

      SyncList = Struct.new(:amount, :list)

      class Synchronize < Riddl::Implementation #{{{
        def response
          syncs = @a[0]
          id = @p[0].value
          amount = @p[1].value.to_i

          syncs[id] ||= SyncList.new(amount,[])
          syncs[id].amount = amount if syncs[id].amount < amount
          if syncs[id].list.length ==  amount - 1
            syncs[id].list.each do |cb|
              Riddl::Client.new(cb).put
            end
            syncs.delete(id)
          else
            syncs[id].list << @h['CPEE_CALLBACK']
            @headers << Riddl::Header.new('CPEE-CALLBACK','true')
          end
          nil
        end
      end #}}}

      def self::implementation(opts)
        opts[:sync] = {}

        Proc.new do
          on resource do
            run Synchronize, opts[:sync] if post 'sync'
          end
        end
      end
    end
  end
end
