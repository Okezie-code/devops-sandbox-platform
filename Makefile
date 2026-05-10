.PHONY: up down create destroy logs health simulate clean

up:
	docker compose up -d

	nohup ./platform/cleanup_daemon.sh \
	> logs/daemon.out 2>&1 &

	nohup ./monitor/health_poller.sh \
	> logs/health_monitor.out 2>&1 &

	python3 platform/api.py &


down:
	@for file in envs/*.json; do \
	   [ -e "$$file" ] || continue; \
	   ENV_ID=$$(jq -r '.id' $$file); \
	   ./platform/destroy_env.sh $$ENV_ID; \
	done

	docker compose down


create:
	@read -p "Environment Name: " name; \
	read -p "TTL Minutes: " ttl; \
	./platform/create_env.sh $$name $$ttl


destroy:
	./platform/destroy_env.sh $(ENV)


logs:
	tail -f logs/$(ENV)/app.log


health:
	@for file in envs/*.json; do \
	   [ -e "$$file" ] || continue; \
	   echo "========================"; \
	   cat $$file; \
	   echo ""; \
	done


simulate:
	./platform/simulate_outage.sh \
	--env $(ENV) \
	--mode $(MODE)


clean:
	rm -rf logs/*
	rm -rf envs/*
	rm -rf nginx/conf.d/*
